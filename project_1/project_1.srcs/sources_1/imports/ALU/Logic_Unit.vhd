library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Logic_Unit is
    Port (
        A        : in  STD_LOGIC_VECTOR (15 downto 0);
        B        : in  STD_LOGIC_VECTOR (15 downto 0);
        Op       : in  STD_LOGIC_VECTOR (1 downto 0);
        Result   : out STD_LOGIC_VECTOR (15 downto 0);
        Zero     : out STD_LOGIC;
        Negative : out STD_LOGIC
    );
end Logic_Unit;

architecture Behavioral of Logic_Unit is
begin

    process (A, B, Op)
        variable res_v : STD_LOGIC_VECTOR (15 downto 0);
    begin
        case Op is
            when "00" =>
                res_v := A and B;
            when "01" =>
                res_v := A or B;
            when "10" =>
                res_v := A xor B;
            when "11" =>
                res_v := not A;
            when others =>
                res_v := (others => '0');
        end case;

        Result   <= res_v;
        Negative <= res_v(15);

        if res_v = x"0000" then
            Zero <= '1';
        else
            Zero <= '0';
        end if;
    end process;

end Behavioral;
