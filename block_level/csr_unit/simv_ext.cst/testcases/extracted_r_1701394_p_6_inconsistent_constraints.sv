class c_1701394_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701394_6;
    c_1701394_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1010xxxz1z11zxxzz0xxzx001z00x0x1zxxzxzzzzzzxxxxzzzxxzzzzxxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
