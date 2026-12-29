class ApplicationController < ActionController::API
  include SecureHeaders
  include Authenticable

  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :record_invalid
  rescue_from ActiveRecord::RecordNotUnique, with: :record_not_unique
  rescue_from ActionController::ParameterMissing, with: :parameter_missing

  private

  # エラーレスポンスの共通形式:
  #   { status: 'ERROR', message: <概要>, errors: <詳細> }
  # errors はバリデーション失敗時は { 属性名 => [メッセージ, ...] }、
  # それ以外のエラーでは空配列。
  def render_error(message:, status:, errors: [])
    render json: { status: 'ERROR', message: message, errors: errors }, status: status
  end

  def render_validation_error(record)
    render_error(
      message: 'Validation failed',
      status: :unprocessable_entity,
      errors: record.errors.messages
    )
  end

  def record_not_found(error)
    render_error(message: 'Not Found', status: :not_found, errors: [error.message])
  end

  def record_invalid(error)
    render_validation_error(error.record)
  end

  def record_not_unique(_error)
    render_error(message: 'Conflict', status: :conflict)
  end

  def parameter_missing(error)
    render_error(message: error.message, status: :bad_request)
  end
end
