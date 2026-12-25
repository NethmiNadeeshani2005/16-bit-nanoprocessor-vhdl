library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Slow_Clk is
    Generic (
        DIV_MAX : integer := 1
    );
    Port (
        Clk_in  : in  STD_LOGIC;
        Clk_out : out STD_LOGIC
    );
end Slow_Clk;

architecture Behavioral of Slow_Clk is

    signal count      : integer range 1 to integer'high := 1;
    signal clk_status : STD_LOGIC := '0';

begin

    gen_bypass : if DIV_MAX <= 1 generate
        Clk_out <= Clk_in;
    end generate;

    gen_div : if DIV_MAX > 1 generate
        process (Clk_in)
        begin
            if rising_edge(Clk_in) then
                if count >= DIV_MAX then
                    clk_status <= not clk_status;
                    count      <= 1;
                else
                    count <= count + 1;
                end if;
            end if;
        end process;

        Clk_out <= clk_status;
    end generate;

end Behavioral;
