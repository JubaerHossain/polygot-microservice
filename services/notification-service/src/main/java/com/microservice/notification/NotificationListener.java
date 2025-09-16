package com.microservice.notification;

import org.springframework.amqp.rabbit.annotation.RabbitListener;
import org.springframework.stereotype.Component;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.core.JsonProcessingException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import java.util.Map;

@Component
public class NotificationListener {
    
    private static final Logger logger = LoggerFactory.getLogger(NotificationListener.class);
    private final ObjectMapper objectMapper = new ObjectMapper();
    
    @RabbitListener(queues = "order_notifications")
    public void handleOrderNotification(String message) {
        try {
            Map<String, Object> orderData = objectMapper.readValue(message, Map.class);
            
            // Safe type casting with validation
            String orderId = validateAndGetString(orderData, "order_id");
            Integer userId = validateAndGetInteger(orderData, "user_id");
            String type = validateAndGetString(orderData, "type");
            
            logger.info("Processing notification: {} for order {} user {}", type, orderId, userId);
            
            sendNotification(userId, "Order " + orderId + " has been " + type.replace("_", " "));
            
        } catch (JsonProcessingException e) {
            logger.error("Failed to parse notification message: {}", message, e);
            throw new RuntimeException("Invalid notification message format", e);
        } catch (IllegalArgumentException e) {
            logger.error("Invalid notification data: {}", e.getMessage());
        } catch (Exception e) {
            logger.error("Unexpected error processing notification: {}", e.getMessage(), e);
        }
    }
    
    private String validateAndGetString(Map<String, Object> data, String key) {
        Object value = data.get(key);
        if (value == null || !(value instanceof String)) {
            throw new IllegalArgumentException("Missing or invalid " + key);
        }
        return (String) value;
    }
    
    private Integer validateAndGetInteger(Map<String, Object> data, String key) {
        Object value = data.get(key);
        if (value == null || !(value instanceof Integer)) {
            throw new IllegalArgumentException("Missing or invalid " + key);
        }
        return (Integer) value;
    }
    
    private void sendNotification(Integer userId, String message) {
        // Simulate sending notification (email, SMS, push, etc.)
        logger.info("Notification sent to user {}: {}", userId, message);
    }
}