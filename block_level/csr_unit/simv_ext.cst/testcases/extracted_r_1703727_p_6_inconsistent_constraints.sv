class c_1703727_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703727_6;
    c_1703727_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "010xx1z0x101xz10z11100x00xzz1x0zzzxzxzzxzxxzxxxzzzxzxzxxzzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
