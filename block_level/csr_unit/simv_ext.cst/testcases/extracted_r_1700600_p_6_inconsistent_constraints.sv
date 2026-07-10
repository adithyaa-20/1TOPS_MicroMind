class c_1700600_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700600_6;
    c_1700600_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z100z11z010zzz1x0x11xz0xzx011x1zxzxzxxxzzxzxzxzzxxzzzxxxxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
