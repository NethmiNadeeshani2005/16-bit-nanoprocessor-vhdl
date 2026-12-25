library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity IF_ID_Register is
    Port (
        Clk     : in  STD_LOGIC;
        Res     : in  STD_LOGIC;
        En      : in  STD_LOGIC;
        Flush   : in  STD_LOGIC;
        Ins_In  : in  STD_LOGIC_VECTOR (15 downto 0);
        PC_In   : in  STD_LOGIC_VECTOR (2 downto 0);
        Ins_Out : out STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
        PC_Out  : out STD_LOGIC_VECTOR (2 downto 0) := "000"
    );
end IF_ID_Register;

architecture Behavioral of IF_ID_Register is
begin

    process (Clk)
    begin
        if rising_edge(Clk) then
            if Res = '1' or Flush = '1' then
                Ins_Out <= (others => '0');
                PC_Out  <= "000";
            elsif En = '1' then
                Ins_Out <= Ins_In;
                PC_Out  <= PC_In;
            end if;
        end if;
    end process;

end Behavioral;
