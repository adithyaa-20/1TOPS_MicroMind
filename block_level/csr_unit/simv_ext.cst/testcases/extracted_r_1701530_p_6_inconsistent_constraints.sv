class c_1701530_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701530_6;
    c_1701530_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzzz00xx01x1xz1x1x010x00z1zzz00xzxzzxzxzzxxzxzxzzzzzzzzzxzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
