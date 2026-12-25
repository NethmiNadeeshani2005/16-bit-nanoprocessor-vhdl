library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Status_Flags is
    Port (
        Clk        : in  STD_LOGIC;
        Res        : in  STD_LOGIC;
        Flag_Write : in  STD_LOGIC;
        Z_In       : in  STD_LOGIC;
        N_In       : in  STD_LOGIC;
        V_In       : in  STD_LOGIC;
        C_In       : in  STD_LOGIC;
        DZ_In      : in  STD_LOGIC;
        Z_Out      : out STD_LOGIC := '0';
        N_Out      : out STD_LOGIC := '0';
        V_Out      : out STD_LOGIC := '0';
        C_Out      : out STD_LOGIC := '0';
        DZ_Out     : out STD_LOGIC := '0'
    );
end Status_Flags;

architecture Behavioral of Status_Flags is
begin

    process (Clk)
    begin
        if rising_edge(Clk) then
            if Res = '1' then
                Z_Out  <= '0';
                N_Out  <= '0';
                V_Out  <= '0';
                C_Out  <= '0';
                DZ_Out <= '0';
            elsif Flag_Write = '1' then
                Z_Out  <= Z_In;
                N_Out  <= N_In;
                V_Out  <= V_In;
                C_Out  <= C_In;
                DZ_Out <= DZ_In;
            end if;
        end if;
    end process;

end Behavioral;
