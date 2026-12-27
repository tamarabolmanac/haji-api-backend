class User < ApplicationRecord
  CONFIRMATION_TOKEN_EXPIRATION = 10.minutes
  PASSWORD_RESET_TOKEN_EXPIRATION = 2.hours
  ACCOUNT_DELETION_TOKEN_EXPIRATION = 24.hours
  MAILER_FROM_EMAIL = 'info@hajki.com'

  has_secure_password
  has_many :hike_routes, dependent: :destroy
  has_many :route_likes, dependent: :destroy
  has_many :liked_routes, through: :route_likes, source: :hike_route
  has_many :route_bookmarks, dependent: :destroy
  has_many :bookmarked_routes, through: :route_bookmarks, source: :hike_route
  has_one_attached :avatar
  has_many :active_follows, class_name: "UserFollow", foreign_key: :follower_id, dependent: :destroy
  has_many :following, through: :active_follows, source: :followed
  has_many :passive_follows, class_name: "UserFollow", foreign_key: :followed_id, dependent: :destroy
  has_many :followers, through: :passive_follows, source: :follower
  has_many :blocks_made, class_name: "UserBlock", foreign_key: :blocker_id, dependent: :destroy
  has_many :blocked_users, through: :blocks_made, source: :blocked
  has_many :blocks_received, class_name: "UserBlock", foreign_key: :blocked_id, dependent: :destroy
  
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, presence: true, length: { minimum: 6 }, allow_nil: true
  validates :password_confirmation, presence: true, if: -> { password.present? }
  validates :name, presence: true
  validates :role, presence: true
  validates :city, presence: true
  validates :country, presence: true

  # Ukupna distanca/trajanje se RAČUNAJU iz ruta pri svakom čitanju — bez oslanjanja
  # na keširane kolone total_distance/total_duration (one su znale da zastare jer se
  # finalize_route! radi preko update_columns, koji preskače callback-ove).
  def computed_total_distance
    hike_routes.sum(:distance).to_f.round(2)
  end

  def computed_total_duration
    hike_routes.sum(:duration).to_i
  end

  # Kilometri samo sa ruta snimljenih trackingom (bez rucnih i GPX ruta).
  def tracked_distance
    hike_routes.tracked.sum(:distance).to_f.round(2)
  end

  # Planinarski rejting ("karakter") na osnovu tracked_distance. Vidi HikerRating.
  def hiker_rating
    HikerRating.for_km(tracked_distance)
  end

  def send_confirmation_email!
    UserMailer.confirmation(self, generate_confirmation_token).deliver_later
  end

  def send_password_reset_email!(locale: "sr")
    UserMailer.reset_password(self, generate_password_reset_token, locale: locale).deliver_later
  end

  def send_deletion_confirmation_email!(locale: "sr")
    UserMailer.deletion_confirmation(self, generate_deletion_token, locale: locale).deliver_later
  end

  def confirm!
    update!(email_confirmed_at: Time.current)
  end

  def confirmed?
    email_confirmed_at.present?
  end

  def follow(other_user)
    return if other_user == self
    following << other_user unless following.exists?(other_user.id)
  end

  def unfollow(other_user)
    active_follows.where(followed: other_user).destroy_all
  end

  def following?(other_user)
    following.exists?(other_user.id)
  end

  private

  def generate_confirmation_token
    signed_id(expires_in: CONFIRMATION_TOKEN_EXPIRATION)
  end

  def generate_password_reset_token
    signed_id(purpose: :password_reset, expires_in: PASSWORD_RESET_TOKEN_EXPIRATION)
  end

  def generate_deletion_token
    signed_id(purpose: :account_deletion, expires_in: ACCOUNT_DELETION_TOKEN_EXPIRATION)
  end
end
