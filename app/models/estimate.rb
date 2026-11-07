# == Schema Information
#
# Table name: estimates
#
#  id                      :integer          not null, primary key
#  tree_quantity           :integer          default(1)
#  street                  :string(255)
#  city                    :string(255)
#  stump_removal           :boolean          default(FALSE)
#  vehicle_access          :boolean          default(FALSE)
#  breakables              :boolean          default(FALSE)
#  wood_removal            :boolean          default(FALSE)
#  status                  :integer          default("needs_costs"), not null
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  submission_completed    :boolean          default(FALSE)
#  quote_sent_date         :date
#  quote_accepted_date     :date
#  work_start_date         :date
#  extra_cost              :decimal(10, )
#  extra_cost_notes        :string(255)
#  arborist_id             :integer
#  cancelled_at            :date
#  stumping_only           :boolean          default(FALSE)
#  access_width            :string(255)
#  is_unknown              :boolean          default(FALSE)
#  customer_id             :integer
#  picture_request_sent_at :date
#  followup_sent_at        :datetime
#  work_end_date           :date
#  work_completion_date    :date
#  skip_schedule           :boolean
#  organization_id         :integer
#  pending_permit          :boolean          default(FALSE)
#  site_visit              :boolean          default(FALSE)
#  state                   :string(255)      default("in_progress"), not null
#  state_reason            :string(255)
#  approved                :boolean          default(FALSE)
#
class Estimate < ActiveRecord::Base

	SIGN_DISCOUNT_MESSAGE = 'Discount for Sign Placement'
	SIGN_DISCOUNT = -25.0

	# Fallback only, for an estimate with no organization. Live rates come from
	# Organization#tax_multiplier — see #tax_multiplier below.
	TAX_RATE = 0.13

	before_save :set_status
	before_save :set_timestamps

	has_many :trees, dependent: :destroy
	has_many :tree_images, dependent: :destroy
  has_many :costs, dependent: :destroy
  has_many :notes, dependent: :destroy

  has_many :equipment_assignments, dependent: :destroy
  has_many :vehicles, through: :equipment_assignments

	has_many :taggings, dependent: :destroy
	has_many :tags, through: :taggings

	has_one :invoice, dependent: :destroy
  has_one :site, dependent: :destroy
  has_one :customer_detail, dependent: :destroy
  has_one :quote_scope, dependent: :destroy
	has_many :jobs, dependent: :destroy
	has_many :email_records, dependent: :destroy

	belongs_to :customer, optional: true
	belongs_to :arborist
  belongs_to :organization

  # Cross-org transfer provenance. The source keeps its record; a deep copy is
  # created in the target org with transferred_from pointing back here, so both
  # quotes can show "Transferred From" / "Transferred To".
  belongs_to :transferred_from, class_name: 'Estimate', foreign_key: :transferred_from_estimate_id, optional: true
  has_one :transferred_to, class_name: 'Estimate', foreign_key: :transferred_from_estimate_id, dependent: :nullify

  accepts_nested_attributes_for :site
  accepts_nested_attributes_for :equipment_assignments
  accepts_nested_attributes_for :notes

	scope :submitted, -> { where(submission_completed: true) }
	scope :incomplete, -> { active.where("status < 40") }
	scope :price_required, -> { active.where("status = 0").where(picture_request_sent_at: nil) }
  scope :sent, -> do
     active.where("
      status = 30 OR
      (status < 40 AND picture_request_sent_at IS NOT NULL) OR
      (status < 40 AND followup_sent_at IS NOT NULL)
    ")
  end
  scope :scheduled, -> { active.where("status >= 40 AND status < 70") }
  # scope :cancelled, -> { where(cancelled_at: nil) }
	scope :pending_payment, -> { active.final_invoice_sent }
	# scope :complete, -> { where(status: 8) }
	scope :today, -> { incomplete.where(work_start_date: Date.today) }
	# scope :active, -> { where(is_unknown: false).where("status < 8") }
	scope :active, -> { in_progress.or(on_hold) }
  scope :no_followup, -> { where(followup_sent_at: nil) }
	# scope :unknown, -> { where(is_unknown: true) }
	scope :paid, -> { joins(:invoice).where(invoices: { paid: true }).uniq }
  scope :with_customer, -> { where.not(customer: nil) }
  scope :pre_quote, -> { (price_required.or(pending_quote)).active }
	scope :approved, -> { where(approved: true) }
	scope :with_tags, ->(tag_ids) do
		joins(:taggings).where(taggings: { tag_id: tag_ids }).distinct
	end

	# Core pipeline steps shown in the stats bar. Each maps 1:1 to a status
	# filter value (see for_status) so the stats counts and the filtered list
	# always describe the same set of estimates.
	scope :step_quoting,      -> { in_progress.where(status: [:needs_costs, :pending_quote]) }
	scope :step_quote_sent,   -> { in_progress.where(status: :quote_sent) }
	scope :step_approved,     -> { in_progress.where(status: :approved) }
	scope :step_scheduled,    -> { in_progress.where(status: :work_scheduled) }
	scope :step_working,      -> { in_progress.where(status: [:work_started, :work_paused, :work_completed]) }
	scope :step_invoice_sent, -> { in_progress.where(status: :final_invoice_sent) }

  # Filters
  scope :created_after, -> (filter_string) do
    case filter_string
    when 'one_week'
      where('estimates.created_at >= ?', Date.today - 1.week)
    when 'one_month'
      where('estimates.created_at >= ?', Date.today - 1.month)
    when 'six_months'
      where('estimates.created_at >= ?', Date.today - 6.months)
    when 'one_year'
      where('estimates.created_at >= ?', Date.today - 1.year)
    else
      all
    end
  end



  scope :for_status, -> (filter_string) do
    case filter_string
		when 'active'
			submitted.in_progress.or(submitted.on_hold)
		when 'needs_pricing'
			submitted.in_progress.needs_costs
		when 'quoting'
			submitted.step_quoting
		when 'pre_quote'
			submitted.in_progress.pre_quote
		when 'quote_sent'
			submitted.step_quote_sent
		when 'awaiting_response'
			submitted.in_progress.sent
		when 'to_pay'
			submitted.step_invoice_sent
		when 'approved'
			submitted.step_approved
		when 'scheduled'
			submitted.step_scheduled
		when 'working'
			submitted.step_working
		when 'unknown'
			submitted.unknown
		when 'on_hold'
			submitted.on_hold
		when 'completed'
			submitted.completed
		when 'cancelled'
			cancelled
		when 'transferred'
			transferred
    end
  end

	enum :state, {
		in_progress: 'in_progress',
		on_hold: 'on_hold',
		done: 'done',
		unknown: 'unknown',
		cancelled: 'cancelled',
		transferred: 'transferred'
	}

	enum :difficulty, {
		easy: 'easy',
		medium: 'medium',
		hard: 'hard'
	}

	enum :source, {
		admin_form: 'admin_form',
		customer_form: 'customer_form'
	}


	enum :status, {
		needs_costs: 0,
		needs_arborist: 10,
		pending_quote: 20,
		quote_sent: 30,
		approved: 40,
		work_scheduled: 50,
		work_started: 55,
		work_paused: 57,
		work_completed: 60,
		final_invoice_sent: 70,
		completed: 80
  }

	# Associations
	alias :get_invoice :invoice
	def invoice
		get_invoice || Invoice.new(estimate: self)
	end

	def formatted_status
		return "Invoice Sent" if status == 'final_invoice_sent'
		self.status&.gsub('_', ' ')&.capitalize
	end

	def additional_message
    return 'Picture Request Sent' if read_attribute(:status).to_i < 40 && picture_request_sent_at.present?
    return 'No Response Followup Sent' if read_attribute(:status).to_i < 40 && followup_sent_at.present?
	end

	def quote_sent?
		self.quote_sent_date.present?
	end

	def arborist?
		self.arborist.present?
	end

	def work_scheduled?
		self.work_start_date.present? || self.skip_schedule
	end

	def approved?
		self.approved == true
	end

	def contact_methods
		[self.customer.phone, self.customer.email].compact.join(" | ")
	end

	def preferred_contact_method
		self.customer.preferred_contact.present? ? self.customer.preferred_contact.capitalize : "None given"
	end

	def total_cost
		self.costs.sum(:amount).round(2)
	end

	# The organization's rate, falling back to the historic 13% if an estimate
	# somehow has no organization.
	def tax_multiplier
		organization&.tax_multiplier || TAX_RATE
	end

	def tax_description
		organization&.tax_description.presence || 'HST'
	end

	# What the quote prints beside the tax amount, e.g. "HST (13%)".
	def tax_label
		rate = organization&.tax_rate || (TAX_RATE * 100).round
		"#{tax_description} (#{rate}%)"
	end

	def tax_amount
		(self.total_cost * tax_multiplier).round(2)
	end

	# Kept because the serializer exposes `hst` to the client; tax_amount is the
	# name to use in new code, since the tax is not HST for every organization.
	alias_method :hst, :tax_amount

	def total_cost_with_tax
		(self.total_cost + self.tax_amount).round(2)
	end

  # Where the work happens. Quotes, invoices and receipts always show the site,
  # never the billing address.
  def service_address
    site.full_address
  end

  # The estimate's (secondary) customer's invoice address, shown under the
  # customer on quotes/invoices when one has been entered.
  def invoice_address
    customer_detail&.address&.full_address.presence
  end

	def pdf_quote
    GenerateQuote.call(self)
	end

	def pdf_file_name
		base_name = "#{self.customer.first_name}-#{self.site.address&.street}-#{self.site.address&.city}".gsub('.', '').gsub('\/', '')
		"#{base_name}.pdf"
	end

	def unknown?
		self.is_unknown
	end

	def final?
		self.invoice.present? && self.invoice.paid?
	end

	def paid?
		self.invoice && self.invoice.paid?
	end

	def outstanding_amount
		self.paid? ? 0.0 : self.total_cost
	end

	def set_status(save = false, process_state = true)
		old_status = self.status

		new_status = if(!self.costs.any?)
			:needs_costs
		elsif(self.costs.any? && !self.arborist?)
			:needs_arborist
		elsif(self.arborist? && !self.quote_sent?)
			:pending_quote
		elsif(self.quote_sent? && !self.approved?)
			:quote_sent
		elsif(self.approved? && !self.work_scheduled?)
			:approved
		elsif(self.work_complete? && !self.invoice.sent?)
			:work_completed
		elsif(!self.work_complete? && self.work_scheduled? && !self.jobs.any?(&:started?))
			:work_scheduled
		elsif(!self.work_complete? && self.jobs.any? { |j| j.started? && !j.completed? })
			:work_started
		elsif(!self.work_complete? && self.jobs.any? && !self.work_complete? && !self.invoice.sent?)
			:work_paused
		elsif(self.invoice.sent? && !self.invoice.paid?)
			:final_invoice_sent
		elsif(self.invoice.paid?)
			:completed
    end

		if new_status == :completed
			self.state = 'done'
			self.state_reason = nil
		end

		if process_state && old_status.present?
			if new_status.to_sym != old_status.to_sym && new_status.to_sym != :cancelled
				self.picture_request_sent_at = nil
				self.followup_sent_at = nil
				# 'done' and 'transferred' are terminal: a recomputed status must
				# not knock them back to in_progress.
				if self.state.to_s != 'done' && self.state.to_s != 'transferred'
					self.state = 'in_progress'
					self.state_reason = nil
				end
			end

			# process_tags(old_status, new_status)
		end	

		self.status = new_status

		self.save! if save
	end

	def set_timestamps
		if self.state == 'cancelled'
			self.cancelled_at ||= Time.now
		else
			self.cancelled_at = nil
		end
	end

  def site_visit_required
    status.to_s == 'needs_costs' && site_visit
  end

	def add_system_tag(tag_name)
		tag = organization.tags.find_by(label: tag_name)
		self.taggings.create(tag: tag)
	end

	def invoice_sent_or_skipped?
		self.invoice.sent? || self.skip_schedule
		self.invoice.present? && self.invoice.paid?
	end
end
