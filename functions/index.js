// /**
//  * Import function triggers from their respective submodules:
//  *
//  * const {onCall} = require("firebase-functions/v2/https");
//  * const {onDocumentWritten} = require("firebase-functions/v2/firestore");
//  *
//  * See a full list of supported triggers at https://firebase.google.com/docs/functions
//  */

// const {setGlobalOptions} = require("firebase-functions");
// const {onRequest} = require("firebase-functions/https");
// const logger = require("firebase-functions/logger");

// // For cost control, you can set the maximum number of containers that can be
// // running at the same time. This helps mitigate the impact of unexpected
// // traffic spikes by instead downgrading performance. This limit is a
// // per-function limit. You can override the limit for each function using the
// // `maxInstances` option in the function's options, e.g.
// // `onRequest({ maxInstances: 5 }, (req, res) => { ... })`.
// // NOTE: setGlobalOptions does not apply to functions using the v1 API. V1
// // functions should each use functions.runWith({ maxInstances: 10 }) instead.
// // In the v1 API, each function can only serve one request per container, so
// // this will be the maximum concurrent request count.
// setGlobalOptions({ maxInstances: 10 });

// // Create and deploy your first functions
// // https://firebase.google.com/docs/functions/get-started

// // exports.helloWorld = onRequest((request, response) => {
// //   logger.info("Hello logs!", {structuredData: true});
// //   response.send("Hello from Firebase!");
// // });

/// FILE: functions/index.js (for email sending after Google Sign-In)

// const functions = require("firebase-functions");
// const admin = require("firebase-admin");
// const nodemailer = require("nodemailer");

// admin.initializeApp();

// // Setup nodemailer with Gmail SMTP (replace with your credentials)
// const transporter = nodemailer.createTransport({
//   service: "gmail",
//   auth: {
//     user: "aqsajamil973@gmail.com", // <-- replace with your Gmail
//     pass: "",    // <-- use app password, not Gmail login
//   },
// });

// // Stylish HTML Email Template
// const getWelcomeHtml = (name) => `
// <!DOCTYPE html>
// <html>
// <head>
//   <style>
//     body {
//       font-family: 'Poppins', sans-serif;
//       background: #f9f9f9;
//       color: #333;
//       padding: 40px;
//     }
//     .container {
//       max-width: 600px;
//       margin: auto;
//       background: #ffffff;
//       padding: 30px;
//       border-radius: 10px;
//       box-shadow: 0 4px 10px rgba(0, 0, 0, 0.1);
//     }
//     h1 {
//       color: #6FC5FB;
//     }
//     p {
//       font-size: 16px;
//       line-height: 1.6;
//     }
//     .footer {
//       margin-top: 30px;
//       font-size: 12px;
//       color: #aaa;
//     }
//   </style>
// </head>
// <body>
//   <div class="container">
//     <h1>Welcome to Our App, ${name}!</h1>
//     <p>
//       We're thrilled to have you on board. Enjoy exploring our features and let us know if you need any help!
//     </p>
//     <p>
//       Cheers,<br>
//       The Team
//     </p>
//     <div class="footer">
//       &copy; ${new Date().getFullYear()} Your App Name. All rights reserved.
//     </div>
//   </div>
// </body>
// </html>`;

// // Cloud Function: Sends email after Google sign-in
// exports.sendWelcomeEmail = functions.auth.user().onCreate(async (user) => {
//   if (user.providerData[0].providerId !== 'google.com') return;

//   const mailOptions = {
//     from: 'Your App <your-email@gmail.com>',
//     to: user.email,
//     subject: '🎉 Welcome to Our App!',
//     html: getWelcomeHtml(user.displayName || 'User'),
//   };

//   try {
//     await transporter.sendMail(mailOptions);
//     console.log('✅ Welcome email sent to', user.email);
//   } catch (error) {
//     console.error('❌ Error sending email:', error);
//   }
// });

const functions = require("firebase-functions");
const admin = require("firebase-admin");
const nodemailer = require("nodemailer");

admin.initializeApp();

// 🔐 Use Firebase config for Gmail auth
const gmailEmail = functions.config().gmail.email;
const gmailPassword = functions.config().gmail.password;

// ✅ Setup nodemailer
const transporter = nodemailer.createTransport({
  service: "gmail",
  auth: {
    user: gmailEmail,
    pass: gmailPassword,
  },
});

// ✅ Welcome Email Template
const buildWelcomeEmail = (name = "there") => `<div style="font-family: 'Segoe UI', sans-serif; padding: 30px; background: #f2f4f8;">
<div style="max-width: 600px; margin: auto; background: #fff; border-radius: 12px; box-shadow: 0 4px 20px rgba(0,0,0,0.1); overflow: hidden;">
  <div style="padding: 40px 30px; text-align: center;">
    <h2 style="color: #6FC5FB; margin-bottom: 0;">🎉 Welcome to Our App!</h2>
    <p style="color: #555;">Hi <strong>${name}</strong>,</p>
    <p>We're excited to have you on board. Start exploring and make the most out of your journey with us!</p>
    <a href="https://yourapp.com" style="display: inline-block; margin-top: 25px; padding: 12px 25px; background: #6FC5FB; color: white; text-decoration: none; border-radius: 8px;">Go to App</a>
  </div>
  <div style="background: #6FC5FB; color: white; padding: 20px; text-align: center;">
    Need help? Contact us at <a href="mailto:support@yourapp.com" style="color: #fff; font-weight: bold;">support@yourapp.com</a>
  </div>
</div>
</div>`;

// ✅ Send welcome email on user signup
exports.sendWelcomeEmail = functions.auth.user().onCreate(async (user) => {
  const { email, displayName, providerData } = user;
  if (!email) return;

  const providerId = providerData[0]?.providerId;
  if (providerId !== "google.com" && providerId !== "password") return;

  const mailOptions = {
    from: `"Your App Team" <${gmailEmail}>`,
    to: email,
    subject: "🎉 Welcome to Our App!",
    html: buildWelcomeEmail(displayName),
  };

  try {
    await transporter.sendMail(mailOptions);
    console.log("✅ Welcome email sent to", email);
  } catch (err) {
    console.error("❌ Error sending welcome email:", err);
  }
});

// ✅ Send support email when document created in Firestore
exports.sendSupportEmail = functions.firestore
  .document("support_queries/{queryId}")
  .onCreate(async (snap, context) => {
    const data = snap.data();

    const mailOptions = {
      from: `"CurrencyApp Support" <${gmailEmail}>`,
      to: "festoeventure@gmail.com", // 🔁 change if needed
      subject: `New Support Query: ${data.name}`,
      html: `
  <div style="font-family: Arial, sans-serif; max-width: 600px;">
    <h2 style="color: #1E3A8A;">
      New Support Request
    </h2>
    <div style="background: #f8f9fa; padding: 20px; border-radius: 8px;">
      <p><strong>Name:</strong> ${data.name}</p>
      <p><strong>Email:</strong> ${data.email}</p>
      <p><strong>Timestamp:</strong> ${data.timestamp.toDate().toLocaleString()}</p>
      <h4 style="margin-top: 20px;">Message:</h4>
      <p style="background: white; padding: 15px; border-radius: 4px; border-left: 4px solid #1E3A8A;">
        ${data.message}
      </p>
    </div>
    <p style="margin-top: 20px; font-size: 0.9em; color: #6c757d;">
      This email was automatically generated by CurrencyApp support system.
    </p>
  </div>
      `,
    };

    try {
      await transporter.sendMail(mailOptions);
      console.log("✅ Support email sent");
    } catch (error) {
      console.error("❌ Error sending support email:", error);
      throw new functions.https.HttpsError("internal", "Email failed");
    }
  });
