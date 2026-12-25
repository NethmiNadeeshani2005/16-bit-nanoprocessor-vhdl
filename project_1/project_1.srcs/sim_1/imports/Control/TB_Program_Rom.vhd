library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Program_Rom is
end TB_Program_Rom;

architecture Behavioral of TB_Program_Rom is

    component Program_Rom
        Port (
            memory_select   : in  STD_LOGIC_VECTOR (2 downto 0);
            instruction_bus : out STD_LOGIC_VECTOR (15 downto 0)
        );
    end component;

    signal memory_select_tb   : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal instruction_bus_tb : STD_LOGIC_VECTOR (15 downto 0);

begin

    UUT : Program_Rom
        port map (
            memory_select   => memory_select_tb,
            instruction_bus => instruction_bus_tb
        );

    stim_proc : process
        type rom_expected_t is array (0 to 7) of STD_LOGIC_VECTOR (15 downto 0);
        constant expected_rom : rom_expected_t := (
            x"8205",
            x"8403",
            x"0000",
            x"0000",
            x"0650",
            x"1E50",
            x"0FD8",
            x"C007"
        );
    begin
        for idx in 0 to 7 loop
            memory_select_tb <= std_logic_vector(to_unsigned(idx, 3));
            wait for 20 ns;
            assert (instruction_bus_tb = expected_rom(idx))
                report "TB_Program_Rom failed at address " & integer'image(idx)
                severity error;
        end loop;

        report "TB_Program_Rom completed successfully" severity note;
        wait;
    end process;

end Behavioral;
