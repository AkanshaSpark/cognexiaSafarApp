const nodemailer = require('nodemailer');

const { env } = require('../config/env');

let transporter;

const getTransporter = () => {
  if (transporter) return transporter;

  if (!env.smtpHost || !env.smtpUser || !env.smtpPass) {
    return null;
  }

  transporter = nodemailer.createTransport({
    host: env.smtpHost,
    port: env.smtpPort,
    secure: env.smtpSecure,
    auth: {
      user: env.smtpUser,
      pass: env.smtpPass
    }
  });

  return transporter;
};

const sendOtpEmail = async ({ email, otp }) => {
  const message = `Your Cognexia Safar verification code is ${otp}. It expires in 5 minutes. Do not share it.`;

  const mailer = getTransporter();
  if (!mailer) {
    if (env.nodeEnv === 'production') {
      const error = new Error('Email provider is not configured');
      error.statusCode = 500;
      throw error;
    }

    console.log(`[EMAIL:console] To ${email}: ${message}`);
    return;
  }

  await mailer.sendMail({
    from: env.smtpFrom || env.smtpUser,
    to: email,
    subject: 'Your Cognexia Safar OTP',
    text: message
  });
};

module.exports = {
  sendOtpEmail
};
