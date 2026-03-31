class EmployeePolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      if user.admin?
        scope.where(business_id: user.business_id)
      else
        scope.none
      end
    end
  end

  def index?
    user.admin?
  end

  def create?
    user.admin?
  end
end
