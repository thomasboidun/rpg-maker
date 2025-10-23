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
