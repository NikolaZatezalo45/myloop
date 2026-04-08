class InvoicePdfService
  PAGE_MARGIN   = [50, 50, 50, 50].freeze
  DARK          = "1C1C1C"
  MID_GRAY      = "666666"
  LIGHT_GRAY    = "AAAAAA"
  RULE_COLOR    = "DDDDDD"
  ACCENT        = "007AFF"   # clean blue accent for labels

  def initialize(invoice)
    @invoice  = invoice
    @business = invoice.business
    @rows     = invoice.invoice_logs.includes(log: [:user, :client]).sort_by { |il| il.log.clock_in }
    @total    = @invoice.total
  end

  def render
    Prawn::Document.new(page_size: "A4", margin: PAGE_MARGIN) do |pdf|
      @pdf = pdf
      draw_header
      draw_rule(margin_top: 18, margin_bottom: 20)
      draw_bill_to
      pdf.move_down 20
      draw_sessions_table
      pdf.move_down 16
      draw_totals
      draw_rule(margin_top: 20, margin_bottom: 14)
      draw_balance_due
      draw_rule(margin_top: 16, margin_bottom: 14)
      draw_banking_details
    end.render
  end

  private

  # ── Header ──────────────────────────────────────────────────────────────────

  def draw_header
    w = @pdf.bounds.width
    left_w  = w * 0.55
    right_w = w * 0.45

    top = @pdf.cursor

    # Left: logo (if attached) + business name + contact details
    @pdf.bounding_box([0, top], width: left_w) do
      if @business.logo.attached?
        logo_io = StringIO.new(@business.logo.download)
        @pdf.image logo_io, fit: [140, 60]
        @pdf.move_down 8
      else
        @pdf.text @business.name, size: 24, style: :bold, color: DARK
        @pdf.move_down 6
      end

      contact_lines = [
        @business.owner_name.presence,
        @business.phone.presence,
        @business.email.presence
      ].compact

      contact_lines.each do |line|
        @pdf.text line, size: 10, color: MID_GRAY
      end
    end

    # Right: INVOICE label + meta
    @pdf.bounding_box([left_w, top], width: right_w) do
      @pdf.text "INVOICE", size: 10, style: :bold, align: :right, color: DARK
      @pdf.text @invoice.invoice_number, size: 10, align: :right, color: MID_GRAY
      @pdf.move_down 10

      labeled_row("DATE",        @invoice.invoice_date.strftime("%b %-d, %Y"))
      labeled_row("DUE",         "On Receipt")
      @pdf.move_down 6
      labeled_row("BALANCE DUE", format_amount(@total), value_style: :bold, value_size: 11)
    end
  end

  def labeled_row(label, value, value_style: :normal, value_size: 10)
    @pdf.text label, size: 8, style: :bold, align: :right, color: LIGHT_GRAY
    @pdf.text value, size: value_size, style: value_style, align: :right, color: DARK
  end

  # ── Bill To ─────────────────────────────────────────────────────────────────

  def draw_bill_to
    @pdf.text "BILL TO", size: 8, style: :bold, color: LIGHT_GRAY
    @pdf.move_down 4
    @pdf.text @invoice.billed_to, size: 14, style: :bold, color: DARK
  end

  # ── Sessions Table ───────────────────────────────────────────────────────────

  def draw_sessions_table
    col_widths = sessions_column_widths

    # Header row
    header = [
      cell("DESCRIPTION", font_style: :bold, size: 8, text_color: DARK, borders: [:bottom], border_color: DARK, border_width: 1.5, padding: [0, 6, 8, 0]),
      cell("RATE",        font_style: :bold, size: 8, text_color: DARK, borders: [:bottom], border_color: DARK, border_width: 1.5, padding: [0, 6, 8, 6], align: :right),
      cell("QTY",         font_style: :bold, size: 8, text_color: DARK, borders: [:bottom], border_color: DARK, border_width: 1.5, padding: [0, 6, 8, 6], align: :right),
      cell("AMOUNT",      font_style: :bold, size: 8, text_color: DARK, borders: [:bottom], border_color: DARK, border_width: 1.5, padding: [0, 0, 8, 6], align: :right)
    ]

    data_rows = @rows.map { |il| build_session_row(il) }

    @pdf.table([header] + data_rows, width: @pdf.bounds.width, column_widths: col_widths) do
      cells.borders = []
      cells.padding = [10, 6, 10, 0]
    end
  end

  def build_session_row(il)
    log = il.log
    tz  = "Pretoria"
    date_str     = log.clock_in.in_time_zone(tz).strftime("%-d %B %Y")
    time_str     = "#{log.clock_in.in_time_zone(tz).strftime('%H:%M')} – #{log.clock_out.in_time_zone(tz).strftime('%H:%M')}"
    duration_str = duration_label(log)

    student_str  = "#{log.client.full_name}  ·  "
    subject_str  = log.subject.present? ? "#{log.subject}  ·  " : ""
    description  = "#{date_str}\n#{student_str}#{subject_str}#{log.user.full_name}  ·  #{time_str}  ·  #{duration_str}"

    [
      cell(description, size: 10, text_color: DARK, borders: [:bottom], border_color: RULE_COLOR,
           padding: [10, 6, 10, 0], leading: 3),
      cell(format_amount(il.amount), size: 10, text_color: DARK, borders: [:bottom], border_color: RULE_COLOR,
           padding: [10, 6, 10, 6], align: :right),
      cell("1",                      size: 10, text_color: DARK, borders: [:bottom], border_color: RULE_COLOR,
           padding: [10, 6, 10, 6], align: :right),
      cell(format_amount(il.amount), size: 10, text_color: DARK, borders: [:bottom], border_color: RULE_COLOR,
           padding: [10, 0, 10, 6], align: :right)
    ]
  end

  def sessions_column_widths
    w = @pdf.bounds.width
    [w - 210, 70, 40, 100]
  end

  # ── Totals ───────────────────────────────────────────────────────────────────

  def draw_totals
    right_w  = 170
    left_w   = @pdf.bounds.width - right_w

    rows = [
      totals_row("SUBTOTAL", format_amount(@total)),
      totals_row("TAX (0%)", format_amount(0))
    ]

    @pdf.table(rows, width: @pdf.bounds.width, column_widths: [left_w, right_w / 2, right_w / 2]) do
      cells.borders  = []
      cells.padding  = [3, 0, 3, 0]
      cells.size     = 10
      cells.text_color = DARK
    end
  end

  def totals_row(label, value)
    [
      { content: "", borders: [] },
      { content: label, borders: [], align: :right, text_color: MID_GRAY, size: 10 },
      { content: value, borders: [], align: :right, size: 10 }
    ]
  end

  # ── Balance Due ──────────────────────────────────────────────────────────────

  def draw_balance_due
    @pdf.text "BALANCE DUE", size: 9, style: :bold, align: :right, color: DARK
    @pdf.move_down 4
    @pdf.text "ZAR #{format_amount(@total)}", size: 18, style: :bold, align: :right, color: DARK
    @pdf.move_down 6
  end

  # ── Banking Details ───────────────────────────────────────────────────────────

  def draw_banking_details
    return unless @business.banking_details.present?

    @pdf.text @business.banking_details, size: 9, color: MID_GRAY, leading: 3
  end

  # ── Helpers ───────────────────────────────────────────────────────────────────

  def draw_rule(margin_top: 12, margin_bottom: 12)
    @pdf.move_down margin_top
    @pdf.stroke_color RULE_COLOR
    @pdf.stroke_horizontal_rule
    @pdf.move_down margin_bottom
  end

  def cell(content, **opts)
    { content: content }.merge(opts)
  end

  def format_amount(amount)
    "R#{format('%.2f', amount.to_f).sub('.', ',')}"
  end

  def duration_label(log)
    mins = ((log.clock_out - log.clock_in) / 60).round
    hours = mins / 60
    rem   = mins % 60
    parts = []
    parts << "#{hours}h" if hours > 0
    parts << "#{rem}m"   if rem > 0
    parts.join(" ")
  end
end
