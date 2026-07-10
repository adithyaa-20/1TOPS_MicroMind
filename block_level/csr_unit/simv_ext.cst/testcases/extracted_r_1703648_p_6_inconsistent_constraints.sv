class c_1703648_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703648_6;
    c_1703648_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0001110z011xx1xx11zzx10x1z1zzxzzzzxxxxxxzxxzzxxxxxzxzzxzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
