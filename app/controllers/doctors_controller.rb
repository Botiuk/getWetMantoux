# frozen_string_literal: true

class DoctorsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[index show]
  before_action :set_doctor, only: %i[show edit update]
  before_action :my_formhelpers, only: %i[new create]
  load_and_authorize_resource

  def index
    if user_signed_in? && current_user.admin?
      @pagy, @doctors = pagy(Doctor.includes(:speciality, :personal_card, doctor_photo_attachment: :blob)
                                   .all.order_by_personal_card, items: 12)
    else
      @pagy, @doctors = pagy(Doctor.includes(:speciality, :personal_card, doctor_photo_attachment: :blob)
                                   .where.not(doctor_status: 'fired').order_by_personal_card, items: 12)
    end
  rescue Pagy::OverflowError
    redirect_to doctors_url(page: 1)
  end

  def show; end

  def new
    @doctor = Doctor.new
  end

  def edit
    @users_role_doctor = User.doctor_formhelper(@doctor.user_id)
    @specialities = Speciality.formhelper
  end

  def create
    @doctor = Doctor.new(doctor_params)
    add_doctor_surname
    if @doctor.save
      redirect_to doctors_url, notice: t('notice.create.doctor')
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @doctor.update(doctor_params)
      redirect_to doctors_url, notice: t('notice.update.doctor')
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_doctor
    @doctor = Doctor.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path
  end

  def doctor_params
    params.require(:doctor).permit(:user_id, :speciality_id, :doctor_photo, :doctor_info, :doctor_status,
                                   :doctor_first_name, :doctor_middle_name, :doctor_last_name)
  end

  def my_formhelpers
    @users_role_doctor = User.free_users_with_role_doctor
    @specialities = Speciality.formhelper
  end

  def add_doctor_surname
    personal_card = PersonalCard.where(user_id: @doctor.user_id).first
    @doctor.doctor_first_name = personal_card.first_name
    @doctor.doctor_middle_name = personal_card.middle_name
    @doctor.doctor_last_name = personal_card.last_name
  end
end
