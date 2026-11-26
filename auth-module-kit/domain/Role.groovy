package com.gmsV1

class Role implements Serializable {

    static mapping = {
        table 'app_role'
    }

    String name
    String authority
    String description
    Date dateCreated
    Date lastUpdated

    String getAuthority() {
        name ?: authority
    }

    static hasMany = [users: User, permissions: Permission]

    static constraints = {
        name blank:false, unique:true
        authority nullable:true
        description nullable:true
    }
}
