class c_1702009_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702009_6;
    c_1702009_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1x1xz0xzx0xx01111x1x1z1zzz00x1xzxzzzxzzxxxxxxzxzzxzzxxxzxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
