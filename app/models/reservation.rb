class Reservation < ApplicationRecord
  belongs_to :user
  belongs_to :room

  validates :checkin_at, presence: true
  validates :checkout_at, presence: true
  validates :guest_count, presence: true, numericality: { only_integer: true, greater_than: 0 }

  validate :checkout_after_checkin
  validate :no_overlapping_reservations

  private

  # チェックアウト日がチェックイン日より後か確認
  def checkout_after_checkin
    return if checkout_at.blank? || checkin_at.blank?

    if checkout_at <= checkin_at
      errors.add(:checkout_at, "はチェックイン日より後の日付を選択してください")
    end
  end

  # 重複予約のチェック
  def no_overlapping_reservations
    return if checkin_at.blank? || checkout_at.blank?

    overlapping = Reservation.where(room_id: room_id)
                             .where.not(id: id)
                             .where("checkin_at < ? AND checkout_at > ?", checkout_at, checkin_at)
    if overlapping.exists?
      errors.add(:base, "選択された期間はすでに予約が入っています")
    end
  end
end
