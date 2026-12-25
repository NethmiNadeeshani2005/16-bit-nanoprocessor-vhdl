library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Forwarding_Unit is
    Port (
        ID_Reg_Sel1  : in  STD_LOGIC_VECTOR (2 downto 0);
        ID_Reg_Sel2  : in  STD_LOGIC_VECTOR (2 downto 0);
        EX_Reg_Dest  : in  STD_LOGIC_VECTOR (2 downto 0);
        EX_Reg_Write : in  STD_LOGIC;
        Forward_A    : out STD_LOGIC;
        Forward_B    : out STD_LOGIC
    );
end Forwarding_Unit;

architecture Behavioral of Forwarding_Unit is
begin

    process (ID_Reg_Sel1, ID_Reg_Sel2, EX_Reg_Dest, EX_Reg_Write)
    begin
        if (EX_Reg_Write = '1') and (EX_Reg_Dest /= "000") and (EX_Reg_Dest = ID_Reg_Sel1) then
            Forward_A <= '1';
        else
            Forward_A <= '0';
        end if;

        if (EX_Reg_Write = '1') and (EX_Reg_Dest /= "000") and (EX_Reg_Dest = ID_Reg_Sel2) then
            Forward_B <= '1';
        else
            Forward_B <= '0';
        end if;
    end process;

end Behavioral;
