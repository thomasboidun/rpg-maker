# Object ID linked to param improvement.
PARAM_ALLOCATOR_ITEM = 18
PARAM_ALLOCATOR_RESET_ITEM = 19

# Text displayed in the menu.
PARAM_ALLOCATOR_MENU = "Amélioration"

# Number of “param_plus” items received each time an actor levels up.
PARAM_ALLOCATOR_AMOUNT = 10

# Share 'param plus' items between actors.
PARAM_ALLOCATOR_SHARED = false

# Button labels of command window.
PARAM_ALLOCATOR_OK_BTN = 'OK'
PARAM_ALLOCATOR_RESET_BTN = 'Reset'

# Game Actor Hooks
class Game_Actor < Game_Battler 
  attr_reader :param_plus_available
  
  alias _initialize initialize
  def initialize(actor_id)
    _initialize(actor_id)
    
    if !PARAM_ALLOCATOR_SHARED
      @param_plus_available ||= 0
    end
  end
  
  alias _level_up level_up
  def level_up
    _level_up
    gain_param_plus_item(PARAM_ALLOCATOR_AMOUNT)
  end

  alias _param_plus param_plus
  def param_plus(i, with_equipment = true)
    return _param_plus(i) if with_equipment
    @param_plus[i]
  end

  alias _use_item use_item
  def use_item(item)
    _use_item(item)
    use_reset_param_plus_item if item.id == 19
  end
  
  def gain_param_plus_item(amount)
    # Give 'param_plus' items to the player.
    item = $data_items[PARAM_ALLOCATOR_ITEM]
    $game_party.gain_item(item, amount)
    
    if !PARAM_ALLOCATOR_SHARED
      @param_plus_available += amount
    end
  end
  
  def use_param_plus_item(pid, value)
    add_param(pid, value)
    @param_plus_available -= value if !PARAM_ALLOCATOR_SHARED
    
    item = $data_items[PARAM_ALLOCATOR_ITEM]
    $game_party.lose_item(item, value)
  end

  def use_reset_param_plus_item
    sum = @param_plus.inject(0) {|sum, pts| sum + pts }
    gain_param_plus_item(sum)
    clear_param_plus
  end
end

# Menu Hooks
class Window_MenuCommand < Window_Command
  alias _add_orignal_commands add_original_commands
  def add_original_commands
    _add_orignal_commands
    
    if PARAM_ALLOCATOR_SHARED
      # The command is only activated if the player has at least one 'param_plus' item.
      quantity = $game_party.item_number($data_items[PARAM_ALLOCATOR_ITEM])
    else
      # The command is only activated if an actor has at least one 'param_plus' item.
      quantity = $game_party.members.inject(0) {|sum, actor| sum + actor.param_plus_available }
    end
    
    command_enabled = quantity > 0
    add_command(PARAM_ALLOCATOR_MENU, :param_allocator, command_enabled)
  end
end

class Scene_Menu
  alias _create_command_window create_command_window
  def create_command_window
    _create_command_window
    @command_window.set_handler(:param_allocator, method(:command_personal))
  end

  def on_personal_ok
    case @command_window.current_symbol
    when :skill
      SceneManager.call(Scene_Skill)
    when :equip
      SceneManager.call(Scene_Equip)
    when :status
      SceneManager.call(Scene_Status)
    when :param_allocator
      SceneManager.call(Scene_ParamAllocator)
    end
  end
end

# Param Allocator Windows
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

class Window_ParamAllocator_Command < Window_Command 
	def initialize(x, y)
    @up_switches   = Array.new(8, true)
    @down_switches = Array.new(8, false)
	  super(x, y)
		self.opacity = 0
	end

  def col_max; 2; end
  def alignment; 1; end
  def spacing; 0 end;

	def make_command_list
		add_command('+', :mhp_up,   @up_switches[0])
		add_command('-', :mhp_down, @down_switches[0])
		add_command('+', :mmp_up,   @up_switches[1])
		add_command('-', :mmp_down, @down_switches[1])
		add_command('+', :atk_up,   @up_switches[2])
		add_command('-', :atk_down, @down_switches[2])
		add_command('+', :def_up,   @up_switches[3])
		add_command('-', :def_down, @down_switches[3])
		add_command('+', :mat_up,   @up_switches[4])
		add_command('-', :mat_down, @down_switches[4])
		add_command('+', :mdf_up,   @up_switches[5])
		add_command('-', :mdf_down, @down_switches[5])
		add_command('+', :agi_up,   @up_switches[6])
		add_command('-', :agi_down, @down_switches[6])
		add_command('+', :luk_up,   @up_switches[7])
		add_command('-', :luk_down, @down_switches[7])

    add_command(PARAM_ALLOCATOR_OK_BTN,    :ok,    @down_switches.any?)
    add_command(PARAM_ALLOCATOR_RESET_BTN, :reset, @down_switches.any?)
	end

	def update_command_states_and_refresh(quantity, param_plus)
		quantity > 0 ? enable_up_commands : disable_up_commands

    param_plus.each_with_index do |value, pid|
      value > 0 ? enable_down_command(pid) : disable_down_command(pid)
    end

		refresh
		activate
	end
  
  def enable_up_commands
    @up_switches = Array.new(8, true)
  end
  
  def disable_up_commands
    @up_switches = Array.new(8, false)
  end
  
  def enable_down_command(i)
    @down_switches[i] = true
  end
  
  def disable_down_command(i)
    @down_switches[i] = false
  end
  
  def disable_down_commands
    @down_switches = Array.new(8, false)
  end
end

# Param Allocator Scene
class Scene_ParamAllocator < Scene_MenuBase
  def start
    super
    create_info_window
    create_command_window
  end
  
  def create_info_window
    @info_window = Window_ParamAllocator_Info.new(@actor)
  end

  def create_command_window
    x = @info_window.command_window_x
    y = @info_window.command_window_y
    @command_window = Window_ParamAllocator_Command.new(x, y)

    @command_window.set_handler(:mhp_up, method(:on_up))
    @command_window.set_handler(:mmp_up, method(:on_up))
    @command_window.set_handler(:atk_up, method(:on_up))
    @command_window.set_handler(:def_up, method(:on_up))
    @command_window.set_handler(:mat_up, method(:on_up))
    @command_window.set_handler(:mdf_up, method(:on_up))
    @command_window.set_handler(:agi_up, method(:on_up))
    @command_window.set_handler(:luk_up, method(:on_up))

    @command_window.set_handler(:mhp_down, method(:on_down))
    @command_window.set_handler(:mmp_down, method(:on_down))
    @command_window.set_handler(:atk_down, method(:on_down))
    @command_window.set_handler(:def_down, method(:on_down))
    @command_window.set_handler(:mat_down, method(:on_down))
    @command_window.set_handler(:mdf_down, method(:on_down))
    @command_window.set_handler(:agi_down, method(:on_down))
    @command_window.set_handler(:luk_down, method(:on_down))

    @command_window.set_handler(:ok,     method(:on_ok))
    @command_window.set_handler(:reset,  method(:on_reset))
    @command_window.set_handler(:cancel, method(:return_scene))
  end

  def on_up
    pid = get_param_id(@command_window.current_symbol)
    @info_window.add_param_plus(pid)
    refresh_windows
  end

  def on_down
    pid = get_param_id(@command_window.current_symbol)
    @info_window.remove_param_plus(pid)
    refresh_windows
  end

  def on_ok
    @info_window.apply_param_plus_to_actor
    refresh_windows
  end
  
  def on_reset
    @info_window.reset_param_plus
    refresh_windows
  end

  def get_param_id(symbol)
    param_name_a = symbol.to_s.split('_').first
    case param_name_a
    when 'mhp' then 0
    when 'mmp' then 1
    when 'atk' then 2
    when 'def' then 3
    when 'mat' then 4
    when 'mdf' then 5
    when 'agi' then 6
    when 'luk' then 7
    end
  end

  def refresh_windows
    @info_window.refresh
    @command_window.update_command_states_and_refresh(
      @info_window.remaining_quantity,
      @info_window.param_plus
    )
  end
end