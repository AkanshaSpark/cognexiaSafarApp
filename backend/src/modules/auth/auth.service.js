const bcrypt = require('bcryptjs');
const crypto = require('crypto');
const jwt = require('jsonwebtoken');

const { env } = require('../../config/env');
const { prisma } = require('../../config/prisma');
const { sendOtpEmail } = require('../../services/email.service');
const { sendOtpSms } = require('../../services/sms.service');

const publicUserSelect = {
  id: true,
  name: true,
  email: true,
  mobile: true,
  createdAt: true
};

const createToken = (userId) => {
  return jwt.sign({ userId }, env.jwtSecret, { expiresIn: env.jwtExpiresIn });
};

const normalizeMobile = (mobile = '') => mobile.replace(/\D/g, '');
const normalizeOtp = (otp = '') => String(otp).replace(/\D/g, '');
const otpVerifyAttempts = new Map();

const isEmail = (value = '') => /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(String(value).trim());
const isMobile = (value = '') => /^\d{10}$/.test(normalizeMobile(value));

const normalizeIdentifier = (value = '') => {
  const trimmed = String(value || '').trim();
  if (isEmail(trimmed)) {
    return {
      channel: 'email',
      identifier: trimmed.toLowerCase()
    };
  }

  const mobile = normalizeMobile(trimmed);
  if (isMobile(mobile)) {
    return {
      channel: 'sms',
      identifier: mobile
    };
  }

  return null;
};

const hashOtp = (identifier, otp) => {
  return crypto
    .createHmac('sha256', env.otpPepper)
    .update(`${identifier}:${otp}`)
    .digest('hex');
};

const timingSafeEqual = (left, right) => {
  const leftBuffer = Buffer.from(String(left || ''), 'hex');
  const rightBuffer = Buffer.from(String(right || ''), 'hex');
  return leftBuffer.length === rightBuffer.length && crypto.timingSafeEqual(leftBuffer, rightBuffer);
};

const enforceOtpRequestLimit = async (identifier) => {
  const windowStartedAt = new Date(Date.now() - 5 * 60 * 1000);
  const recentCount = await prisma.otpLog.count({
    where: {
      identifier,
      createdAt: {
        gte: windowStartedAt
      }
    }
  });

  if (recentCount >= 3) {
    const error = new Error('Too many OTP requests. Try again later.');
    error.statusCode = 429;
    throw error;
  }
};

const enforceOtpVerifyLimit = (mobile) => {
  const attempts = otpVerifyAttempts.get(mobile) || 0;
  if (attempts >= 5) {
    const error = new Error('Too many invalid OTP attempts. Please request a new OTP.');
    error.statusCode = 429;
    throw error;
  }
};

const recordFailedOtpAttempt = (mobile) => {
  otpVerifyAttempts.set(mobile, (otpVerifyAttempts.get(mobile) || 0) + 1);
};

const toPublicUser = (user) => ({
  id: user.id,
  name: user.name,
  email: user.email,
  mobile: user.mobile,
  createdAt: user.createdAt
});

const recordLoginActivity = async (userId, { type, channel }) => {
  try {
    await prisma.loginActivity.create({
      data: {
        userId,
        type,
        channel
      }
    });
  } catch (error) {
    console.warn('Unable to record login activity:', error.message);
  }
};

const getLoginMethod = (input) => {
  const trimmed = String(input || '').trim();
  const mobile = normalizeMobile(trimmed);

  if (/^\d{10}$/.test(mobile)) {
    return { type: 'otp', mobile };
  }

  return { type: 'password', email: trimmed.toLowerCase() };
};

const checkAccount = async ({ input }) => {
  const method = getLoginMethod(input);

  const user = method.type === 'otp'
    ? await prisma.user.findUnique({ where: { mobile: method.mobile }, select: publicUserSelect })
    : await prisma.user.findUnique({ where: { email: method.email }, select: publicUserSelect });

  if (!user) {
    const error = new Error('Account not found. Please register first.');
    error.statusCode = 404;
    throw error;
  }

  return {
    user,
    loginMethod: method.type
  };
};

const findUserByIdentifier = (normalized) => {
  if (normalized.channel === 'sms') {
    return prisma.user.findUnique({ where: { mobile: normalized.identifier } });
  }

  return prisma.user.findUnique({ where: { email: normalized.identifier } });
};

const register = async ({ name, email, mobile, password }) => {
  if (!name || !email || !password) {
    const error = new Error('Name, email, and password are required');
    error.statusCode = 400;
    throw error;
  }

  const existingUser = await prisma.user.findFirst({
    where: {
      OR: [
        { email: email.toLowerCase() },
        ...(mobile ? [{ mobile }] : [])
      ]
    }
  });

  if (existingUser) {
    const error = new Error('A user with this email or mobile already exists');
    error.statusCode = 409;
    throw error;
  }

  const hashedPassword = await bcrypt.hash(password, 12);

  const user = await prisma.user.create({
    data: {
      name: name.trim(),
      email: email.toLowerCase().trim(),
      mobile: mobile ? normalizeMobile(mobile) : null,
      password: hashedPassword
    },
    select: publicUserSelect
  });

  await recordLoginActivity(user.id, { type: 'signup', channel: 'password' });

  return {
    user,
    token: createToken(user.id)
  };
};

const requestOtp = async ({ mobile }) => {
  return sendOtp({ input: mobile });
};

const sendOtp = async ({ input, phone, mobile, email }) => {
  const rawInput = input || phone || mobile || email;
  const normalized = normalizeIdentifier(rawInput);

  if (!normalized) {
    const error = new Error('A valid email or 10-digit mobile number is required');
    error.statusCode = 400;
    throw error;
  }

  const user = await findUserByIdentifier(normalized);

  if (!user) {
    const error = new Error('Account not found. Please register first.');
    error.statusCode = 404;
    throw error;
  }

  await enforceOtpRequestLimit(normalized.identifier);

  const otp = crypto.randomInt(100000, 999999).toString();
  const expiry = new Date(Date.now() + 5 * 60 * 1000);
  const otpHash = hashOtp(normalized.identifier, otp);

  await prisma.otpLog.create({
    data: {
      identifier: normalized.identifier,
      channel: normalized.channel,
      otpCode: otpHash,
      expiresAt: expiry,
      userId: user.id
    }
  });

  if (normalized.channel === 'sms') {
    await sendOtpSms({ mobile: normalized.identifier, otp });
  } else {
    await sendOtpEmail({ email: normalized.identifier, otp });
  }

  return {
    message: 'OTP sent successfully',
    channel: normalized.channel,
    expiresInSeconds: 300,
    devOtp: env.nodeEnv === 'production' ? undefined : otp
  };
};

const verifyOtp = async ({ input, phone, mobile, email, otp }) => {
  const rawInput = input || phone || mobile || email;
  const normalized = normalizeIdentifier(rawInput);
  const normalizedOtp = normalizeOtp(otp);

  if (!normalized || !/^\d{6}$/.test(normalizedOtp)) {
    const error = new Error('Email/mobile and 6-digit OTP are required');
    error.statusCode = 400;
    throw error;
  }

  enforceOtpVerifyLimit(normalized.identifier);

  const user = await findUserByIdentifier(normalized);

  if (!user) {
    const error = new Error('Account not found. Please register first.');
    error.statusCode = 404;
    throw error;
  }

  const otpLog = await prisma.otpLog.findFirst({
    where: {
      identifier: normalized.identifier,
      isVerified: false
    },
    orderBy: {
      createdAt: 'desc'
    }
  });

  const isExpired = !otpLog || otpLog.expiresAt.getTime() < Date.now();
  const isOtpValid = otpLog && timingSafeEqual(otpLog.otpCode, hashOtp(normalized.identifier, normalizedOtp));

  if (!isOtpValid || isExpired) {
    recordFailedOtpAttempt(normalized.identifier);
    if (otpLog) {
      await prisma.otpLog.update({
        where: { id: otpLog.id },
        data: { attempts: { increment: 1 } }
      });
    }
    const error = new Error(isExpired ? 'OTP expired. Please request a new OTP.' : 'Invalid OTP');
    error.statusCode = 401;
    throw error;
  }

  await prisma.otpLog.update({
    where: { id: otpLog.id },
    data: {
      isVerified: true,
      verifiedAt: new Date()
    }
  });

  otpVerifyAttempts.delete(normalized.identifier);
  await recordLoginActivity(user.id, { type: 'login', channel: normalized.channel });

  return {
    user: toPublicUser(user),
    token: createToken(user.id)
  };
};

const login = async ({ email, password }) => {
  if (!email || !password) {
    const error = new Error('Email and password are required');
    error.statusCode = 400;
    throw error;
  }

  const user = await prisma.user.findUnique({
    where: { email: email.toLowerCase().trim() }
  });

  const isValidPassword = user ? await bcrypt.compare(password, user.password) : false;

  if (!user || !isValidPassword) {
    const error = new Error('Invalid email or password');
    error.statusCode = 401;
    throw error;
  }

  await recordLoginActivity(user.id, { type: 'login', channel: 'password' });

  return {
    user: toPublicUser(user),
    token: createToken(user.id)
  };
};

const updateMe = async (userId, { name, email, mobile }) => {
  const data = {};

  if (name !== undefined) data.name = String(name).trim();
  if (email !== undefined) data.email = String(email).trim().toLowerCase();
  if (mobile !== undefined) data.mobile = normalizeMobile(mobile);

  const user = await prisma.user.update({
    where: { id: userId },
    data,
    select: publicUserSelect
  });

  return { user };
};

module.exports = {
  checkAccount,
  login,
  register,
  requestOtp,
  sendOtp,
  updateMe,
  verifyOtp
};
