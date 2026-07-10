class c_1703184_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703184_6;
    c_1703184_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101x1xxzx10z1x0x0z010xx00zxz1x1zzxzxzzzxxxzzxzzzzxxzzxzxzzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
