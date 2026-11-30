class Bug < ApplicationRecord
    belongs_to :project
    belongs_to :user
    has_many :comments, dependent: :destroy

    validates :title, :description, :replication, :priority, :status, presence: true

    attribute :priority, default: 'low'
    attribute :status, default: 'open'

    PRIORITY = %w[low routine urgent].freeze
    STATUS =%w[open in\ progress closed].freeze

    def self.priority_options
        PRIORITY.map { |p| [p.capitalize, p] }
    end

    def self.status_options
        STATUS.map { |s| [s.capitalize, s] }
    end
end
