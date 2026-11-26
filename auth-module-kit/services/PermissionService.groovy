package com.gmsV1

import grails.gorm.transactions.Transactional

@Transactional
class PermissionService {

    /**
     * Seeds or ensures all AppModule permissions exist for the given user.
     * Uses module defaults for regular users, or all-true for administrators.
     */
    void seedDefaultPermissions(User user, boolean forceReset = false) {
        if (!user || !user.id) return

        boolean adminUser = user.isAdmin() || user.username == 'admin'

        AppModule.values().each { AppModule mod ->
            UserPermission perm = UserPermission.findByUserAndModuleCode(user, mod.code)
            if (!perm) {
                perm = new UserPermission(
                    user: user,
                    moduleCode: mod.code,
                    canView: adminUser ? true : mod.defaultView,
                    canCreate: adminUser ? true : mod.defaultCreate,
                    canEdit: adminUser ? true : mod.defaultEdit,
                    canDelete: adminUser ? true : mod.defaultDelete
                )
                perm.save(flush: true, failOnError: true)
            } else if (forceReset) {
                perm.canView = adminUser ? true : mod.defaultView
                perm.canCreate = adminUser ? true : mod.defaultCreate
                perm.canEdit = adminUser ? true : mod.defaultEdit
                perm.canDelete = adminUser ? true : mod.defaultDelete
                perm.save(flush: true, failOnError: true)
            }
        }
    }

    /**
     * Retrieves all permissions for a user, sorted standard modules first, sensitive second.
     * Automatically ensures any newly introduced AppModule is seeded.
     */
    List<UserPermission> getPermissionsForUser(User user) {
        if (!user) return []
        seedDefaultPermissions(user, false)
        List<UserPermission> list = UserPermission.findAllByUser(user)
        list.sort { a, b ->
            AppModule modA = AppModule.fromCode(a.moduleCode)
            AppModule modB = AppModule.fromCode(b.moduleCode)
            if (modA?.category != modB?.category) {
                return modA?.category == 'STANDARD' ? -1 : 1
            }
            return (modA?.displayName ?: a.moduleCode) <=> (modB?.displayName ?: b.moduleCode)
        }
        return list
    }

    /**
     * Updates permissions for a user from submitted form parameters.
     */
    Map updatePermissions(User user, Map params) {
        if (!user) {
            return [success: false, message: 'Invalid user specified.']
        }

        seedDefaultPermissions(user, false)

        AppModule.values().each { AppModule mod ->
            UserPermission perm = UserPermission.findByUserAndModuleCode(user, mod.code)
            if (perm) {
                perm.canView = params.boolean("perm_${mod.code}_view") ?: false
                perm.canCreate = params.boolean("perm_${mod.code}_create") ?: false
                perm.canEdit = params.boolean("perm_${mod.code}_edit") ?: false
                perm.canDelete = params.boolean("perm_${mod.code}_delete") ?: false
                perm.save(flush: true, failOnError: true)
            }
        }

        return [success: true, message: "Permissions for ${user.fullName ?: user.username} updated successfully."]
    }

    /**
     * Resets a user's permissions back to system baseline defaults.
     */
    Map resetToDefaults(User user) {
        if (!user) {
            return [success: false, message: 'Invalid user specified.']
        }
        seedDefaultPermissions(user, true)
        return [success: true, message: "Permissions for ${user.fullName ?: user.username} have been reset to system defaults."]
    }

    /**
     * Checks if a user has a specific permission on a module.
     * Administrators always return true.
     */
    boolean hasPermission(User user, String moduleCode, String action = 'view') {
        if (!user) return false
        if (user.isAdmin() || user.username == 'admin') return true

        UserPermission perm = UserPermission.findByUserAndModuleCode(user, moduleCode)
        if (!perm) return false

        switch (action.toLowerCase()) {
            case 'view': return perm.canView
            case 'create': return perm.canCreate
            case 'edit': return perm.canEdit
            case 'delete': return perm.canDelete
            default: return false
        }
    }

    /**
     * Returns a permission map ready to be stored in session for fast UI rendering.
     */
    Map<String, Map<String, Boolean>> getPermissionMap(User user) {
        if (!user) return [:]

        boolean adminUser = user.isAdmin() || user.username == 'admin'
        Map<String, Map<String, Boolean>> map = [:]

        AppModule.values().each { AppModule mod ->
            if (adminUser) {
                map[mod.code] = [view: true, create: true, edit: true, delete: true]
            } else {
                UserPermission perm = UserPermission.findByUserAndModuleCode(user, mod.code)
                map[mod.code] = [
                    view: perm ? perm.canView : mod.defaultView,
                    create: perm ? perm.canCreate : mod.defaultCreate,
                    edit: perm ? perm.canEdit : mod.defaultEdit,
                    delete: perm ? perm.canDelete : mod.defaultDelete
                ]
            }
        }
        return map
    }
}
