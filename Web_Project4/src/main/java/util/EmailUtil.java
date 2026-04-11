/**
 *
 * Author : Nguyen Trung Hieu & Nguyen Thi Phuong Linh
 * Date : 30/03/2026
 * Description : Ham tien ich gui email (cau hinh SMTP, gui mail xac thuc, thong bao).
 */
package util;

import jakarta.mail.*;
import jakarta.mail.internet.*;
import java.util.Properties;

public class EmailUtil {

    public static void sendEmail(String to, String subject, String content)
            throws MessagingException {

        final String fromEmail = System.getenv("PRJ301_MAIL_FROM_EMAIL");
        final String password = System.getenv("PRJ301_MAIL_APP_PASSWORD");

        if (fromEmail == null || fromEmail.isBlank()
                || password == null || password.isBlank()) {
            throw new MessagingException("Missing email secrets: PRJ301_MAIL_FROM_EMAIL and/or PRJ301_MAIL_APP_PASSWORD");
        }

        Properties props = new Properties();
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");

        Session session = Session.getInstance(props,
            new Authenticator() {
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(fromEmail, password);
                }
            });

        MimeMessage message = new MimeMessage(session);
        message.setFrom(new InternetAddress(fromEmail));
        message.setRecipients(Message.RecipientType.TO,
                InternetAddress.parse(to));
        message.setSubject(subject, "UTF-8");
        message.setText(content, "UTF-8");

        Transport.send(message);
    }
}
