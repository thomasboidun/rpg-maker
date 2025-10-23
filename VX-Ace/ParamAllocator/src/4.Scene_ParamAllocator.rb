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