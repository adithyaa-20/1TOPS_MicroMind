class c_1703925_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703925_6;
    c_1703925_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxzxxx0z1z011x0zz01x0zz0xzzz11zzxzxxxzxxxzzzxxxxxxxzzzzxzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
