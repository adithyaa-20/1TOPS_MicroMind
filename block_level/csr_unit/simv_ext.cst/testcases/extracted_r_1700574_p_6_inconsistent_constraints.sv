class c_1700574_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700574_6;
    c_1700574_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1010xx0x0001x0010z0zzz100z0x1z0xxzxzxzzzxzzxzzxxzzzxzxxxzxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
