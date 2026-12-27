# Log mails arrive by email: every signed-in user reads them and can start a fetch, only admins delete them.
class LogMailPolicy < ApplicationPolicy
  def index? = true
  def show? = true
  def summary? = show?
  def fetch? = true
  def fetch_status? = fetch?
  def destroy? = user.admin?

  class Scope < ApplicationPolicy::Scope
    def resolve = scope.all
  end
end
