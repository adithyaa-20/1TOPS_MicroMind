class c_1701744_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701744_6;
    c_1701744_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx10z0z1zz00z0xzx1z1z011001xz00zzzxzxzzxxxzzzxzzxzxzzxzxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
