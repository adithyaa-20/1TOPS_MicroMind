class c_1705096_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705096_6;
    c_1705096_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz1xx0100011zx11x01x010zx00xx00zzxzxxxxzxzxzxzxzxxxxzxzzxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
