package com.bloodbank.servlets;

import com.bloodbank.util.FirebaseConfig;
import com.google.cloud.firestore.Firestore;
import org.json.JSONObject;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.Map;

@WebServlet(name = "SubscribeServlet", urlPatterns = {"/api/subscribe"})
public class SubscribeServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
            
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        String email = request.getParameter("email");
        JSONObject result = new JSONObject();

        if (email == null || email.trim().isEmpty() || !email.contains("@")) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            result.put("success", false);
            result.put("error", "Valid email address is required.");
            response.getWriter().write(result.toString());
            return;
        }

        try {
            Firestore db = FirebaseConfig.getFirestore();
            
            // Basic idempotency check can go here if needed, but append is fine.
            
            Map<String, Object> data = new HashMap<>();
            data.put("email", email.trim());
            data.put("subscribed_at", LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss")));
            data.put("status", "ACTIVE");
            
            db.collection("subscribers").add(data).get();
            
            result.put("success", true);
            response.getWriter().write(result.toString());

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            result.put("success", false);
            result.put("error", "Failed to register subscription due to internal error.");
            response.getWriter().write(result.toString());
        }
    }
}
