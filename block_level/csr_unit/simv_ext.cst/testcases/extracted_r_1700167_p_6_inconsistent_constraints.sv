class c_1700167_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700167_6;
    c_1700167_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xxzz0zx0x0111zx1100xz0xxx1000xzxxzxxzxxzxzzxzzxxzzzxxzzxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
