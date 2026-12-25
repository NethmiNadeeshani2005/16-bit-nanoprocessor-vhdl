library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ALU is
    Port (
        A        : in  STD_LOGIC_VECTOR (15 downto 0);
        B        : in  STD_LOGIC_VECTOR (15 downto 0);
        ALU_Op   : in  STD_LOGIC_VECTOR (3 downto 0);
        Result   : out STD_LOGIC_VECTOR (15 downto 0);
        Carry    : out STD_LOGIC;
        Overflow : out STD_LOGIC;
        Zero     : out STD_LOGIC;
        Negative : out STD_LOGIC;
        Div_Zero : out STD_LOGIC
    );
end ALU;

architecture Behavioral of ALU is

    component Arithmetic_Unit
        Port (
            A        : in  STD_LOGIC_VECTOR (15 downto 0);
            B        : in  STD_LOGIC_VECTOR (15 downto 0);
            Op       : in  STD_LOGIC_VECTOR (1 downto 0);
            Result   : out STD_LOGIC_VECTOR (15 downto 0);
            Carry    : out STD_LOGIC;
            Overflow : out STD_LOGIC;
            Zero     : out STD_LOGIC;
            Negative : out STD_LOGIC;
            Div_Zero : out STD_LOGIC
        );
    end component;

    component Logic_Unit
        Port (
            A        : in  STD_LOGIC_VECTOR (15 downto 0);
            B        : in  STD_LOGIC_VECTOR (15 downto 0);
            Op       : in  STD_LOGIC_VECTOR (1 downto 0);
            Result   : out STD_LOGIC_VECTOR (15 downto 0);
            Zero     : out STD_LOGIC;
            Negative : out STD_LOGIC
        );
    end component;

    signal arith_res : STD_LOGIC_VECTOR (15 downto 0);
    signal arith_c   : STD_LOGIC;
    signal arith_v   : STD_LOGIC;
    signal arith_z   : STD_LOGIC;
    signal arith_n   : STD_LOGIC;
    signal arith_dz  : STD_LOGIC;

    signal logic_res : STD_LOGIC_VECTOR (15 downto 0);
    signal logic_z   : STD_LOGIC;
    signal logic_n   : STD_LOGIC;

begin

    U_Arithmetic : Arithmetic_Unit
        port map (
            A        => A,
            B        => B,
            Op       => ALU_Op(1 downto 0),
            Result   => arith_res,
            Carry    => arith_c,
            Overflow => arith_v,
            Zero     => arith_z,
            Negative => arith_n,
            Div_Zero => arith_dz
        );

    U_Logic : Logic_Unit
        port map (
            A        => A,
            B        => B,
            Op       => ALU_Op(1 downto 0),
            Result   => logic_res,
            Zero     => logic_z,
            Negative => logic_n
        );

    process (ALU_Op, arith_res, arith_c, arith_v, arith_z, arith_n, arith_dz,
             logic_res, logic_z, logic_n)
    begin
        case ALU_Op(3 downto 2) is
            when "00" =>
                Result   <= arith_res;
                Carry    <= arith_c;
                Overflow <= arith_v;
                Zero     <= arith_z;
                Negative <= arith_n;
                Div_Zero <= arith_dz;
            when "01" =>
                Result   <= logic_res;
                Carry    <= '0';
                Overflow <= '0';
                Zero     <= logic_z;
                Negative <= logic_n;
                Div_Zero <= '0';
            when others =>
                Result   <= (others => '0');
                Carry    <= '0';
                Overflow <= '0';
                Zero     <= '0';
                Negative <= '0';
                Div_Zero <= '0';
        end case;
    end process;

end Behavioral;
