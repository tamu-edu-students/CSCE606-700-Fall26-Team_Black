class Bug < ApplicationRecord
    belongs_to :project, touch: true
    belongs_to :user
    has_many :comments, dependent: :destroy

    validates :title, :description, :replication, :priority, :status, presence: true
    validate :status_remains_closed, on: :update

    attribute :priority, default: "low"
    attribute :status, default: "open"

    PRIORITY = %w[low medium high urgent].freeze
    STATUS = %w[open in_progress closed].freeze
    validates :status, inclusion: { in: STATUS }

    def self.priority_options
        PRIORITY.map { |p| [ p.capitalize, p ] }
    end

    def self.status_options
        STATUS.map { |s| [ s.humanize, s ] }
    end

    def status_change_allowed_by?(user)
        return false unless user

        !closed? && (user_id == user.id || project.status_change_allowed_by?(user))
    end

    def editable_by?(user)
        return false unless user

        user_id == user.id
    end

    def closed?
        status == "closed"
    end

    private

    def status_remains_closed
        if status_in_database == "closed" && status_changed?
            errors.add(:status, "can't be changed after the bug is closed")
        end
    end
end
