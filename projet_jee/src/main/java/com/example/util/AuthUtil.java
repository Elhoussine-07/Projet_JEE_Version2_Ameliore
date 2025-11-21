package com.example.util;

import com.example.model.Student;

public class AuthUtil {
    

    public static boolean isAdmin(Student user) {
        return user != null && "admin".equals(user.getRole());
    }

    public static boolean canModify(Student user, Long ownerId) {
        if (user == null || ownerId == null) {
            return false;
        }
        return isAdmin(user) || user.getId().equals(ownerId);
    }
}

