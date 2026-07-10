class c_1701070_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701070_6;
    c_1701070_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxzz00zz1xxzx0x1zzx000100z0zx10xzxzxzxzxxzzzzxxzzxxzzzxzzxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
