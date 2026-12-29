const nodemailer = require('nodemailer');

const host = process.env.SMTP_HOST;
const port = Number(process.env.SMTP_PORT || 465);

const transport = host
  ? nodemailer.createTransport({
    host,
    port,
    secure: port === 465,
    auth: { user: process.env.SMTP_USER, pass: process.env.SMTP_PASS },
  })
  : null;

const mailReady = Boolean(transport);

/** Sends one email; throws when it could not be sent. */
async function sendMail({ to, subject, text, html }) {
  if (!transport) throw new Error('Email is not set up (SMTP_HOST is empty).');
  await transport.sendMail({
    from: process.env.MAIL_FROM || process.env.SMTP_USER,
    to,
    subject,
    text,
    html,
  });
}

/** The reset code email, in Arabic and English. */
function resetCodeMail(name, code, minutes) {
  const hello = name ? `مرحباً ${name}،` : 'مرحباً،';
  return {
    subject: `${code} هو رمز إعادة تعيين كلمة المرور - SmartPlanet`,
    text:
      `${hello}\n\nرمز إعادة تعيين كلمة المرور الخاص بك: ${code}\n` +
      `تنتهي صلاحية الرمز بعد ${minutes} دقائق. إذا لم تطلب هذا الرمز، يرجى تجاهل هذه الرسالة.\n\n` +
      `Your SmartPlanet password reset code is ${code}. It expires in ${minutes} minutes.`,
    html: `
<div dir="rtl" style="font-family:Tahoma,Arial,sans-serif;background:#f6f1e7;padding:24px">
  <div style="max-width:460px;margin:auto;background:#fffdf8;border-radius:16px;padding:28px;border:1px solid #e6dccb">
    <h2 style="color:#1f4a2b;margin:0 0 8px">SmartPlanet 🌿</h2>
    <p style="color:#201b16;font-size:15px">${hello}</p>
    <p style="color:#201b16;font-size:15px">رمز إعادة تعيين كلمة المرور الخاص بك:</p>
    <div style="font-size:34px;letter-spacing:8px;font-weight:bold;color:#1f4a2b;background:#eef4ec;border-radius:12px;padding:14px;text-align:center" dir="ltr">${code}</div>
    <p style="color:#6b625a;font-size:13px">تنتهي صلاحية الرمز بعد ${minutes} دقائق. إذا لم تطلب هذا الرمز، يرجى تجاهل هذه الرسالة.</p>
    <p style="color:#6b625a;font-size:12px" dir="ltr">Your password reset code. It expires in ${minutes} minutes.</p>
  </div>
</div>`,
  };
}

module.exports = { mailReady, sendMail, resetCodeMail };
