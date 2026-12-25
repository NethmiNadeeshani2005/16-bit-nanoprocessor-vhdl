library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Immediate_MUX is
    Port (
        Reg_In  : in  STD_LOGIC_VECTOR (15 downto 0);
        Imm_In  : in  STD_LOGIC_VECTOR (15 downto 0);
        Imm_Sel : in  STD_LOGIC;
        Op_Out  : out STD_LOGIC_VECTOR (15 downto 0)
    );
end Immediate_MUX;

architecture Behavioral of Immediate_MUX is

    component Mux_16_2_to_1
        Port (
            I0 : in  STD_LOGIC_VECTOR (15 downto 0);
            I1 : in  STD_LOGIC_VECTOR (15 downto 0);
            S  : in  STD_LOGIC;
            Y  : out STD_LOGIC_VECTOR (15 downto 0)
        );
    end component;

begin

    U_Mux : Mux_16_2_to_1
        port map (
            I0 => Reg_In,
            I1 => Imm_In,
            S  => Imm_Sel,
            Y  => Op_Out
        );

end Behavioral;
