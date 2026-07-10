class c_1703759_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703759_6;
    c_1703759_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxzx10zx01xzz11xxx0x1zzxzxz00xz1xxzzzxxxzzxxzzxzzxzzzxzxzzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
