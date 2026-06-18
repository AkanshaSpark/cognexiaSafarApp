const { env } = require('../config/env');

const toE164 = (mobile) => {
  const digits = String(mobile || '').replace(/\D/g, '');
  if (digits.startsWith('91') && digits.length === 12) {
    return `+${digits}`;
  }
  if (digits.length === 10) {
    return `${env.smsDefaultCountryCode}${digits}`;
  }
  if (String(mobile || '').trim().startsWith('+')) {
    return String(mobile).trim();
  }
  return `+${digits}`;
};

const sendWithTwilio = async ({ to, message }) => {
  const hasTwilioConfig =
    env.twilioAccountSid &&
    env.twilioAuthToken &&
    (env.twilioFromNumber || env.twilioMessagingServiceSid);

  if (!hasTwilioConfig) {
    const error = new Error('Twilio SMS configuration is incomplete');
    error.statusCode = 500;
    throw error;
  }

  const body = new URLSearchParams({
    To: to,
    Body: message
  });

  if (env.twilioMessagingServiceSid) {
    body.set('MessagingServiceSid', env.twilioMessagingServiceSid);
  } else {
    body.set('From', env.twilioFromNumber);
  }

  const response = await fetch(
    `https://api.twilio.com/2010-04-01/Accounts/${env.twilioAccountSid}/Messages.json`,
    {
      method: 'POST',
      headers: {
        Authorization: `Basic ${Buffer.from(`${env.twilioAccountSid}:${env.twilioAuthToken}`).toString('base64')}`,
        'Content-Type': 'application/x-www-form-urlencoded'
      },
      body
    }
  );

  if (!response.ok) {
    const payload = await response.json().catch(() => ({}));
    const error = new Error(payload.message || 'Unable to send SMS');
    error.statusCode = response.status >= 500 ? 502 : 400;
    throw error;
  }
};

const sendOtpSms = async ({ mobile, otp }) => {
  const to = toE164(mobile);
  const message = `Your Cognexia Safar verification code is ${otp}. It expires in 5 minutes. Do not share it.`;

  if (env.smsProvider === 'twilio') {
    await sendWithTwilio({ to, message });
    return;
  }

  if (env.nodeEnv === 'production') {
    const error = new Error('SMS provider is not configured');
    error.statusCode = 500;
    throw error;
  }

  console.log(`[SMS:console] To ${to}: ${message}`);
};

module.exports = {
  sendOtpSms,
  toE164
};
