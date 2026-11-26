package com.gmsV1

class ActiveSession {
    User user
    String sessionKey
    String ipAddress
    Date loginAt
    Date lastSeenAt
    Date expiresAt
    Boolean active = true
    Date dateCreated
    static constraints = { sessionKey blank:false,unique:true; ipAddress nullable:true; loginAt nullable:true; lastSeenAt nullable:true; expiresAt nullable:true }
}
