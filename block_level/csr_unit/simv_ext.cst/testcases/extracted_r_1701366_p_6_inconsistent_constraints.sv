class c_1701366_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701366_6;
    c_1701366_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111z1100x00x010xx01100z10zxxxzzxxzzxzxzzxxzzzxzxxzzzzxzxxzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
