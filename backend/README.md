# Cognexia Safar Backend

Express + Prisma + PostgreSQL backend for the Flutter app.

## pgAdmin Database Setup

1. Open pgAdmin 4.
2. Expand your local PostgreSQL server.
3. Right-click `Databases`.
4. Click `Create` > `Database`.
5. Set database name to:

```text
cogexiai_safar
```

6. Keep owner as `postgres`, then save.
7. Open `backend/.env`.
8. Replace `YOUR_PASSWORD` with your real PostgreSQL password:

```env
DATABASE_URL="postgresql://postgres:your_real_password@localhost:5432/cogexiai_safar?schema=public"
```

## Install And Run

From the backend folder:

```bash
npm install
npm run prisma:generate
npm run prisma:migrate
npm run dev
```

The API will run at:

```text
http://localhost:5000/api
```

Health check:

```text
GET http://localhost:5000/api/health
```

## Main API Routes

```text
POST /api/auth/register
POST /api/auth/login
POST /api/auth/check-account
POST /api/auth/send-otp
POST /api/auth/verify-otp
POST /api/auth/otp/request
POST /api/auth/otp/verify
GET  /api/auth/me

POST  /api/bookings
GET   /api/bookings/my
GET   /api/bookings/:id
PATCH /api/bookings/:id/cancel

POST  /api/payments/create
PATCH /api/payments/:id/status

POST /api/ai/chat
```

Protected routes need this header:

```text
Authorization: Bearer YOUR_LOGIN_TOKEN
```

## Flutter Base URL

Android emulator:

```text
http://10.0.2.2:5000/api
```

Flutter web or desktop:

```text
http://localhost:5000/api
```

## Important

Keep API secrets only in `backend/.env`. Do not put Gemini or database secrets inside Flutter files.

## OTP Login With SMS

The Flutter login flow already calls:

```text
POST /api/auth/send-otp
POST /api/auth/verify-otp
```

For local development, keep:

```env
SMS_PROVIDER="console"
```

If SMTP is not configured, the backend prints email OTPs to the terminal too. In development only, the OTP is also returned to the Flutter app as a helper message.

For real SMS with a free Twilio trial:

1. Create a Twilio trial account.
2. Verify your own phone number in Twilio.
3. Get `Account SID` and `Auth Token` from the Twilio Console.
4. Get a trial SMS-capable Twilio phone number, or create a Messaging Service.
5. Set these in `backend/.env`:

```env
SMS_PROVIDER="twilio"
SMS_DEFAULT_COUNTRY_CODE="+91"
OTP_PEPPER="use_a_long_random_secret_different_from_jwt"
TWILIO_ACCOUNT_SID="AC..."
TWILIO_AUTH_TOKEN="..."
TWILIO_FROM_NUMBER="+1..."
# Or use this instead of TWILIO_FROM_NUMBER:
TWILIO_MESSAGING_SERVICE_SID=""
```

Twilio trial SMS is useful for development, but trial accounts can only send to verified recipient numbers and have limited free units. Use a paid/approved sender before production launch.

For email OTP with Gmail SMTP:

1. Enable 2-Step Verification on the Gmail account.
2. Create a Google App Password.
3. Set these values in `backend/.env`:

```env
SMTP_HOST="smtp.gmail.com"
SMTP_PORT=587
SMTP_SECURE=false
SMTP_USER="your_email@gmail.com"
SMTP_PASS="your_16_character_app_password"
SMTP_FROM="Cognexia Safar <your_email@gmail.com>"
```

## OTP Database Table

The migration creates `otp_logs`:

```sql
CREATE TABLE "otp_logs" (
  "id" TEXT PRIMARY KEY,
  "identifier" TEXT NOT NULL,
  "channel" TEXT NOT NULL,
  "otpCode" TEXT NOT NULL,
  "expiresAt" TIMESTAMP(3) NOT NULL,
  "isVerified" BOOLEAN NOT NULL DEFAULT false,
  "attempts" INTEGER NOT NULL DEFAULT 0,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "verifiedAt" TIMESTAMP(3),
  "userId" TEXT REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE
);
```

`otpCode` stores an HMAC hash, not the raw OTP.
