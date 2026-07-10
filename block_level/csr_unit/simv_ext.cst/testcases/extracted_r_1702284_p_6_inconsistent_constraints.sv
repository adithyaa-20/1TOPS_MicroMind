class c_1702284_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702284_6;
    c_1702284_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x0xzzx0zzz111z0xz110x0xz1z0z10zzzxzzxzxxxxxxzxzzxzzxzzxzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
