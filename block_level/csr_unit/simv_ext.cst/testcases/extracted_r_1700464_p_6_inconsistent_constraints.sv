class c_1700464_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700464_6;
    c_1700464_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z010xz0zzxzx1zxz1x0xx111xxx0xxxxxxzxzxzxxxxxzzxxzxzzxzzxzzxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
