class Window_ParamAllocator_Info < Window_Base
  attr_reader :param_plus
  attr_reader :command_window_x
  attr_reader :command_window_y

  def initialize(actor)    
    @actor = actor
    @item = $data_items[PARAM_ALLOCATOR_ITEM]

    @param_plus = Array.new(8, 0)

		@command_window_x = 0
		@command_window_y = line_height * 7
    
    super(0, 0, Graphics.width, Graphics.height)
    
    refresh
		activate
  end

  def actor=(actor)
    return if @actor == actor
    @actor = actor
    refresh
  end
  
  def available_quantity
    quantity = 0
    if PARAM_ALLOCATOR_SHARED
      quantity = $game_party.item_number(@item)
    else
      quantity = @actor.param_plus_available
    end
    quantity
  end
  
  def remaining_quantity; available_quantity - total_param_plus; end

  def total_param_plus; @param_plus.inject(0) {|sum, pts| sum + pts }; end
  
  def can_add_param_plus; remaining_quantity > 0; end

  def add_param_plus(i); @param_plus[i] += 1 if can_add_param_plus; end

  def remove_param_plus(i); @param_plus[i] -= 1 if @param_plus[i] > 0; end

  def apply_param_plus_to_actor
    @param_plus.each_with_index do |value, pid|
      if available_quantity > 0 && value > 0
        @actor.use_param_plus_item(pid, value)
      end
    end
    reset_param_plus
  end
  
  def reset_param_plus   
    @param_plus = Array.new(8, 0)
  end

  def refresh
    contents.clear
    draw_stats_points (line_height * 0)
    draw_horz_line    (line_height * 1)
    draw_actor_info   (line_height * 2)
    draw_horz_line    (line_height * 6)
    draw_params       (line_height * 7)
  end

  def draw_stats_points(y)
		x = 0
		width = contents_width - (22 * 3)
    enabled = available_quantity > 0
		draw_item_name(@item, x, y, enabled, width)
		
    width = 22
    x = contents_width - (22 * 3)
    text = sprintf("%2d", available_quantity)
    change_color(normal_color)
    draw_text(x, y, width, line_height, text, 2)
    
    width = 22
    x = contents_width - (22 * 2)
    change_color(system_color)
    draw_text(x, y, width, line_height, '→', 1)

    width = 22
    x = contents_width - width
    text = sprintf("%2d", available_quantity - total_param_plus)
    change_color(total_param_plus == 0 ? normal_color : power_down_color)
    draw_text(x, y, width, line_height, text, 2)
    
    change_color(normal_color)
  end

	def draw_actor_info(y)
		draw_actor_face(@actor, 8, y)
    draw_actor_simple_status(@actor, 112, y)
	end

	def draw_params(y)
		8.times {|i| draw_param(y + (line_height * i), i) }
	end

	def draw_param(y, i)
    # Draw param name (HP Max, MP Max, Attack, Defense, ...)
    command_width = 68
    command_cols  = 2
    
    param_name       = Vocab::param(i)
    param_name_x     = command_width * command_cols + standard_padding
    param_name_width = 95
    
    change_color(system_color)
		draw_text(param_name_x, y, param_name_width, line_height, param_name)
    
    # Draw param value (without equipments)
    param_value       = @actor.param_base(i) + @actor.param_plus(i, false)
    param_value_str   = sprintf("%4d", param_value)
    param_value_x     = param_name_x + param_name_width + standard_padding
    param_value_width = 44
    
    change_color(normal_color)
    draw_text(param_value_x, y, param_value_width, line_height, param_value_str, 2)
    
    # Draw plus
    plus_x = param_value_x + param_value_width
    plus_width = 22
    
    change_color(system_color)
    draw_text(plus_x, y, plus_width, line_height, '+', 1)
    
    # Draw the number of points allocated
    nb_pts       = @param_plus[i]
    nb_pts_str   = sprintf("%2d", nb_pts)
    nb_pts_x     = plus_x + plus_width
    nb_pts_width = 22
    
    change_color(nb_pts == 0 ? normal_color : power_up_color)
    draw_text(nb_pts_x, y, nb_pts_width, line_height, nb_pts_str, 2)
    
    # Draw arrow
    arrow_x     = nb_pts_x + nb_pts_width
    arrow_width = 22
    
    change_color(system_color)
    draw_text(arrow_x, y, arrow_width, line_height, '→', 1)
    
    # Draw result
    res       = param_value + nb_pts
    res_str   = sprintf("%4d", res)
    res_x     = arrow_x + arrow_width
    res_width = 44
    
    change_color(res == param_value ? normal_color : power_up_color)
    draw_text(res_x, y, res_width, line_height, res_str, 2)
    
    # Draw left chevron symbol
    l_hook_x     = res_x + res_width
    l_hook_width = 11
    
    change_color(system_color)
    draw_text(l_hook_x, y, l_hook_width, line_height, '[', 2)
    
    # Draw result with equipments
    eq_res       = @actor.param(i) + nb_pts
    eq_res_str   = sprintf("%4d", eq_res)
    eq_res_x     = l_hook_x + l_hook_width
    eq_res_width = 44
    
    change_color(res == param_value ? normal_color : power_up_color)
    draw_text(eq_res_x, y, eq_res_width, line_height, eq_res_str, 2)
    
    # Draw right chevron symbol
    r_hook_x     = eq_res_x + eq_res_width
    r_hook_width = 11
    
    change_color(system_color)
    draw_text(r_hook_x, y, r_hook_width, line_height, ']', 0)
    
    # Reset text color
    change_color(normal_color)
	end

  def draw_horz_line(y)
    line_y = y + line_height / 2 - 1
    contents.fill_rect(0, line_y, contents_width, 2, line_color)
  end

  def line_color
    color = normal_color
    color.alpha = 48
    color
  end
end
