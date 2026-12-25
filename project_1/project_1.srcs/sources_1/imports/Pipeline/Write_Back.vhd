library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Write_Back is
    Port (
        ALU_Result : in  STD_LOGIC_VECTOR (15 downto 0);
        Reg_Dest   : in  STD_LOGIC_VECTOR (2 downto 0);
        Reg_Write  : in  STD_LOGIC;
        Div_Zero   : in  STD_LOGIC;
        WB_Data    : out STD_LOGIC_VECTOR (15 downto 0);
        WB_Addr    : out STD_LOGIC_VECTOR (2 downto 0);
        WB_WE      : out STD_LOGIC
    );
end Write_Back;

architecture Behavioral of Write_Back is
begin

    WB_Data <= ALU_Result;
    WB_Addr <= Reg_Dest;
    WB_WE   <= '1' when (Reg_Write = '1' and Div_Zero = '0' and Reg_Dest /= "000") else '0';

end Behavioral;
