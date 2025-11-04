const nodemailer = require('nodemailer');

// Create transporter (only in production)
let transporter = null;

if (process.env.NODE_ENV === 'production' && process.env.SMTP_USER) {
  transporter = nodemailer.createTransporter({
    host: process.env.SMTP_HOST,
    port: process.env.SMTP_PORT,
    secure: false, // true for 465, false for other ports
    auth: {
      user: process.env.SMTP_USER,
      pass: process.env.SMTP_PASS
    }
  });
}

const sendVerificationEmail = async (email, token, name) => {
  if (!transporter) {
    console.log('📧 DEV MODE: Email verification would be sent to:', email);
    console.log('🔗 Verification link: http://localhost:3000/api/auth/verify-email/' + token);
    return;
  }

  const verificationUrl = `${process.env.APP_URL}/api/auth/verify-email/${token}`;

  const mailOptions = {
    from: `"${process.env.APP_NAME}" <${process.env.SMTP_USER}>`,
    to: email,
    subject: `Verify your ${process.env.APP_NAME} account`,
    html: `
      <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
        <h2>Welcome to ${process.env.APP_NAME}!</h2>
        <p>Hi ${name},</p>
        <p>Thank you for signing up! Please verify your email address by clicking the button below:</p>
        <div style="text-align: center; margin: 30px 0;">
          <a href="${verificationUrl}" 
             style="background-color: #00C896; color: white; padding: 12px 30px; text-decoration: none; border-radius: 5px; display: inline-block;">
            Verify Email Address
          </a>
        </div>
        <p>Or copy and paste this link in your browser:</p>
        <p><a href="${verificationUrl}">${verificationUrl}</a></p>
        <p>This link will expire in 24 hours.</p>
        <p>If you didn't create an account, please ignore this email.</p>
        <hr>
        <p style="color: #666; font-size: 12px;">
          This email was sent by ${process.env.APP_NAME}
        </p>
      </div>
    `
  };

  await transporter.sendMail(mailOptions);
};

const sendPasswordResetEmail = async (email, token, name) => {
  if (!transporter) {
    console.log('📧 DEV MODE: Password reset would be sent to:', email);
    console.log('🔗 Reset link: http://localhost:3000/reset-password?token=' + token);
    return;
  }

  const resetUrl = `${process.env.FRONTEND_URL}/reset-password?token=${token}`;

  const mailOptions = {
    from: `"${process.env.APP_NAME}" <${process.env.SMTP_USER}>`,
    to: email,
    subject: `Reset your ${process.env.APP_NAME} password`,
    html: `
      <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
        <h2>Password Reset Request</h2>
        <p>Hi ${name},</p>
        <p>You requested to reset your password. Click the button below to set a new password:</p>
        <div style="text-align: center; margin: 30px 0;">
          <a href="${resetUrl}" 
             style="background-color: #FF6B6B; color: white; padding: 12px 30px; text-decoration: none; border-radius: 5px; display: inline-block;">
            Reset Password
          </a>
        </div>
        <p>Or copy and paste this link in your browser:</p>
        <p><a href="${resetUrl}">${resetUrl}</a></p>
        <p>This link will expire in 10 minutes.</p>
        <p>If you didn't request this, please ignore this email.</p>
        <hr>
        <p style="color: #666; font-size: 12px;">
          This email was sent by ${process.env.APP_NAME}
        </p>
      </div>
    `
  };

  await transporter.sendMail(mailOptions);
};

module.exports = {
  sendVerificationEmail,
  sendPasswordResetEmail
};