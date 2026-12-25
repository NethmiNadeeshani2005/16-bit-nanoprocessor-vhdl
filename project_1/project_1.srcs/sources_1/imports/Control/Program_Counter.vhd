library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Program_Counter is
    Port (
        D   : in  STD_LOGIC_VECTOR (2 downto 0);
        En  : in  STD_LOGIC;
        Clk : in  STD_LOGIC;
        Res : in  STD_LOGIC;
        Q   : out STD_LOGIC_VECTOR (2 downto 0) := "000"
    );
end Program_Counter;

architecture Behavioral of Program_Counter is

    component Mux_2_to_1
        Port (
            I0 : in  STD_LOGIC;
            I1 : in  STD_LOGIC;
            S  : in  STD_LOGIC;
            Y  : out STD_LOGIC
        );
    end component;

    component D_FF
        Port (
            D   : in  STD_LOGIC;
            Clk : in  STD_LOGIC;
            Res : in  STD_LOGIC;
            Q   : out STD_LOGIC
        );
    end component;

    signal D_next : STD_LOGIC_VECTOR (2 downto 0);
    signal Q_int  : STD_LOGIC_VECTOR (2 downto 0) := "000";

begin

    gen_pc_bits : for i in 0 to 2 generate
        U_Mux : Mux_2_to_1
            port map (
                I0 => Q_int(i),
                I1 => D(i),
                S  => En,
                Y  => D_next(i)
            );

        U_DFF : D_FF
            port map (
                D   => D_next(i),
                Clk => Clk,
                Res => Res,
                Q   => Q_int(i)
            );
    end generate;

    Q <= Q_int;

end Behavioral;
