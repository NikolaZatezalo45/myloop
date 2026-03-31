class ClientPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      # Allow clients to view only their own logs
      scope.where(client_id: user.id)
    end
  end

  def index?
    # Only clients can access their dashboard
    user.client?
  end
end
