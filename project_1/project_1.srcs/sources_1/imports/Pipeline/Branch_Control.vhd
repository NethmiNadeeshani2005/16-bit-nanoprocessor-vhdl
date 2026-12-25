library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Branch_Control is
    Port (
        Branch_En    : in  STD_LOGIC;
        Branch_Type  : in  STD_LOGIC;
        Op_A         : in  STD_LOGIC_VECTOR (15 downto 0);
        Op_B         : in  STD_LOGIC_VECTOR (15 downto 0);
        Branch_Taken : out STD_LOGIC
    );
end Branch_Control;

architecture Behavioral of Branch_Control is
begin

    process (Branch_En, Branch_Type, Op_A, Op_B)
    begin
        if Branch_En = '1' then
            if Branch_Type = '0' then
                if Op_A = Op_B then
                    Branch_Taken <= '1';
                else
                    Branch_Taken <= '0';
                end if;
            else
                if signed(Op_A) < signed(Op_B) then
                    Branch_Taken <= '1';
                else
                    Branch_Taken <= '0';
                end if;
            end if;
        else
            Branch_Taken <= '0';
        end if;
    end process;

end Behavioral;
