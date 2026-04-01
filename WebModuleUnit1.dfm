object WebModule1: TWebModule1
  Actions = <
    item
      Name = 'WebActionItemLogin'
      PathInfo = '/login'
      OnAction = WebModule1WebActionItemLoginAction
    end
    item
      MethodType = mtGet
      Name = 'WebActionItemGetUsers'
      PathInfo = '/users'
      OnAction = WebModule1WebActionItemGetUsersAction
    end
    item
      MethodType = mtPost
      Name = 'WebActionItemAddUser'
      PathInfo = '/users/add'
      OnAction = WebModule1WebActionItemAddUserAction
    end
    item
      MethodType = mtDelete
      Name = 'WebActionItemDeleteUser'
      PathInfo = '/users/*'
      OnAction = WebModule1WebActionItemDeleteUserAction
    end
    item
      MethodType = mtPut
      Name = 'WebActionItemUpdateUser'
      PathInfo = '/users'
      OnAction = WebModule1WebActionItemUpdateUserAction
    end
    item
      MethodType = mtGet
      Name = 'WebActionItemGetRoles'
      PathInfo = '/roles'
      OnAction = WebModule1WebActionItemGetRolesAction
    end
    item
      MethodType = mtPut
      Name = 'WebActionItemUpdateRoles'
      PathInfo = '/roles'
      OnAction = WebModule1WebActionItemUpdateRoleAction
    end
    item
      MethodType = mtPost
      Name = 'WebActionItemAddRoles'
      PathInfo = '/roles'
      OnAction = WebModule1WebActionItemAddRoleAction
    end
    item
      MethodType = mtDelete
      Name = 'WebActionItemDeleteRoles'
      PathInfo = '/roles/*'
      OnAction = WebModule1WebActionItemDeleteRoleAction
    end
    item
      MethodType = mtPost
      Name = 'WebActionItemCustomerCreateAction'
      PathInfo = '/customers'
    end
    item
      Default = True
      Name = 'DefaultHandler'
      PathInfo = '/'
      OnAction = WebModule1DefaultHandlerAction
    end>
  Height = 230
  Width = 415
end
