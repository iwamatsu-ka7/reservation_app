class ReservationsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_room, only: [:new, :confirm, :create, :edit, :update]
  before_action :set_reservation, only: [:edit, :update, :destroy]

  def index
    @reservations = current_user.reservations.includes(:room).order(created_at: :desc)
  end

  def new
    @reservation = @room.reservations.new
  end

  def confirm
    @reservation = @room.reservations.new(reservation_params)
    @reservation.user = current_user

    if @reservation.invalid?
      flash.now[:alert] = @reservation.errors.full_messages.join("、")
      render "rooms/show", status: :unprocessable_entity
    end
  end

  def create
    @reservation = @room.reservations.new(reservation_params)
    @reservation.user = current_user

    if params[:back]
      render "rooms/show", status: :unprocessable_entity
      return
    end

    if @reservation.save
      redirect_to reservations_path, notice: "施設の予約が完了しました。"
    else
      render "rooms/show", status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @reservation.update(reservation_params)
      redirect_to reservations_path, notice: "予約内容を更新しました。"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @reservation.destroy
    redirect_to reservations_path, notice: "予約を削除しました。", status: :see_other
  end

  private

  def set_room
    @room = Room.find(params[:room_id])
  end

  def set_reservation
    @reservation = current_user.reservations.find(params[:id])
  end

  def reservation_params
    params.require(:reservation).permit(:checkin_at, :checkout_at, :guest_count)
  end
end
