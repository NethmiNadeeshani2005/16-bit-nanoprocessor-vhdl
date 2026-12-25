library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Program_Rom is
    Port (
        memory_select   : in  STD_LOGIC_VECTOR (2 downto 0);
        instruction_bus : out STD_LOGIC_VECTOR (15 downto 0)
    );
end Program_Rom;

architecture Behavioral of Program_Rom is

    type rom_type is array (0 to 7) of STD_LOGIC_VECTOR (15 downto 0);

    constant program_rom : rom_type := (
        x"8205", -- 0: ADDI R1, R0, 5
        x"8403", -- 1: ADDI R2, R0, 3
        x"0000", -- 2: NOP (ADD R0, R0, R0)
        x"0000", -- 3: NOP (ADD R0, R0, R0)
        x"0650", -- 4: ADD  R3, R1, R2
        x"1E50", -- 5: SUB  R7, R1, R2
        x"0FD8", -- 6: ADD  R7, R7, R3
        x"C007"  -- 7: JMP  7
    );

begin

    instruction_bus <= program_rom(to_integer(unsigned(memory_select)));

end Behavioral;
