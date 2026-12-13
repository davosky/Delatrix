# Log mails arrive by email: every signed-in user reads them, only admins delete them.
class LogMailPolicy < ApplicationPolicy
  def index? = true
  def show? = true
  def summary? = show?
  def destroy? = user.admin?

  class Scope < ApplicationPolicy::Scope
    def resolve = scope.all
  end
end
