import nodemailer from 'nodemailer';
import { ENV } from '../config/env';
import {
  VERIFICATION_BODY,
  VERIFICATION_SUBJECT,
} from '../constants/defualtValues';

const transporter = nodemailer.createTransport({
  host: 'smtp.gmail.com',
  auth: {
    user: ENV.EMAIL_USER,
    pass: ENV.EMAIL_PASS,
  },
  secure: true,
  port: ENV.SMTP_SECURE_PORT,
});

export async function sendVerificationEmail(
  receiver: string,
  code: string
): Promise<boolean> {
  // Skip email sending if TESTING mode is enabled
  if (ENV.TESTING) {
    console.log(
      '🧪 [TESTING MODE] Email sending disabled. Verification code:',
      code
    );
    return true;
  }

  try {
    const info = await transporter.sendMail({
      from: `"Kletz" <${ENV.EMAIL_USER}>`,
      to: receiver,
      subject: VERIFICATION_SUBJECT,
      text: `${VERIFICATION_BODY} ${code}`,
      html: `<p>${VERIFICATION_BODY} <b>${code}</b></p>`,
    });

    console.log('Message sent: %s', info.messageId);

    return true;
  } catch (err) {
    console.error('Error while sending mail', err);
    return false;
  }
}
