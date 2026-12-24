library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Arithmetic_Unit is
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
end Arithmetic_Unit;

architecture Behavioral of Arithmetic_Unit is

    component Add_Sub_16
        Port (
            Control  : in  STD_LOGIC;
            A        : in  STD_LOGIC_VECTOR (15 downto 0);
            B        : in  STD_LOGIC_VECTOR (15 downto 0);
            S        : out STD_LOGIC_VECTOR (15 downto 0);
            Carry    : out STD_LOGIC;
            Overflow : out STD_LOGIC;
            Zero     : out STD_LOGIC;
            Negative : out STD_LOGIC
        );
    end component;

    component Multiplier_16
        Port (
            A        : in  STD_LOGIC_VECTOR (15 downto 0);
            B        : in  STD_LOGIC_VECTOR (15 downto 0);
            P        : out STD_LOGIC_VECTOR (15 downto 0);
            Overflow : out STD_LOGIC;
            Zero     : out STD_LOGIC;
            Negative : out STD_LOGIC
        );
    end component;

    component Divider_16
        Port (
            A        : in  STD_LOGIC_VECTOR (15 downto 0);
            B        : in  STD_LOGIC_VECTOR (15 downto 0);
            Q        : out STD_LOGIC_VECTOR (15 downto 0);
            Overflow : out STD_LOGIC;
            Zero     : out STD_LOGIC;
            Negative : out STD_LOGIC;
            Div_Zero : out STD_LOGIC
        );
    end component;

    signal addsub_s  : STD_LOGIC_VECTOR (15 downto 0);
    signal addsub_c  : STD_LOGIC;
    signal addsub_v  : STD_LOGIC;
    signal addsub_z  : STD_LOGIC;
    signal addsub_n  : STD_LOGIC;

    signal mul_p     : STD_LOGIC_VECTOR (15 downto 0);
    signal mul_v     : STD_LOGIC;
    signal mul_z     : STD_LOGIC;
    signal mul_n     : STD_LOGIC;

    signal div_q     : STD_LOGIC_VECTOR (15 downto 0);
    signal div_v     : STD_LOGIC;
    signal div_z     : STD_LOGIC;
    signal div_n     : STD_LOGIC;
    signal div_dz    : STD_LOGIC;

begin

    U_Add_Sub_16 : Add_Sub_16
        port map (
            Control  => Op(0),
            A        => A,
            B        => B,
            S        => addsub_s,
            Carry    => addsub_c,
            Overflow => addsub_v,
            Zero     => addsub_z,
            Negative => addsub_n
        );

    U_Multiplier_16 : Multiplier_16
        port map (
            A        => A,
            B        => B,
            P        => mul_p,
            Overflow => mul_v,
            Zero     => mul_z,
            Negative => mul_n
        );

    U_Divider_16 : Divider_16
        port map (
            A        => A,
            B        => B,
            Q        => div_q,
            Overflow => div_v,
            Zero     => div_z,
            Negative => div_n,
            Div_Zero => div_dz
        );

    process (Op, addsub_s, addsub_c, addsub_v, addsub_z, addsub_n,
             mul_p, mul_v, mul_z, mul_n,
             div_q, div_v, div_z, div_n, div_dz)
    begin
        case Op is
            when "00" | "01" =>
                Result   <= addsub_s;
                Carry    <= addsub_c;
                Overflow <= addsub_v;
                Zero     <= addsub_z;
                Negative <= addsub_n;
                Div_Zero <= '0';
            when "10" =>
                Result   <= mul_p;
                Carry    <= '0';
                Overflow <= mul_v;
                Zero     <= mul_z;
                Negative <= mul_n;
                Div_Zero <= '0';
            when "11" =>
                Result   <= div_q;
                Carry    <= '0';
                Overflow <= div_v;
                Zero     <= div_z;
                Negative <= div_n;
                Div_Zero <= div_dz;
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
