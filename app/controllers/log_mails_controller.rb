class LogMailsController < ApplicationController
  before_action :set_log_mail, only: %i[show summary destroy]

  def index
    authorize LogMail
    @q = policy_scope(LogMail).ransack(params[:q])
    @log_mails = @q.result.newest_first
      .select(:id, :log_code, :log_date, :server_fqdn, :server_ip).page(params[:page])
  end

  def show; end

  def summary
    @jails = @log_mail.jail_summaries.by_name
  end

  # Starts the mailbox download now instead of waiting for the recurring job;
  # the page then follows it through fetch_status and reloads the list when it is over.
  def fetch
    authorize LogMail
    flash[:fetch_job_id] = LogMailFetchJob.perform_later.job_id
    redirect_to log_mails_path, status: :see_other
  end

  def fetch_status
    authorize LogMail
    status = LogMailFetchJob.status(params.expect(:job_id))
    render json: { status: status, message: t(".#{status}") }
  end

  def destroy
    @log_mail.destroy!
    redirect_to log_mails_path, notice: t(".destroyed"), status: :see_other
  end

  private

  def set_log_mail
    @log_mail = policy_scope(LogMail).find(params[:id])
    authorize @log_mail
  end
end
