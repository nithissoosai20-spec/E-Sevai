package com.gmsV1

class LoginHistory {
    User user
    String eventType
    String ipAddress
    String userAgent
    Boolean success = false
    Date dateCreated
    static constraints = { eventType blank:false; ipAddress nullable:true; userAgent nullable:true; success nullable:false }
}
