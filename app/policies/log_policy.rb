class LogPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      if user.admin?
        scope.joins(:user).where(users: { business_id: user.business_id })
      elsif user.employee?
        scope.where(user: user)
      else
        scope.none
      end
    end
  end

  def index?
    user.admin? || user.employee?
  end

  def create?
    user.admin? || record.user == user
  end

  def show?
    user.admin? || record.user == user
  end

  def update?
    user.admin? || record.user == user
  end

  def destroy?
    user.admin? && record.user.business_id == user.business_id
  end
end
