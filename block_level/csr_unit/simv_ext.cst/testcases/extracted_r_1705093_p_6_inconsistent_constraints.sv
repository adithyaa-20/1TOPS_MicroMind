class c_1705093_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705093_6;
    c_1705093_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx000x1011z0xzxxxx00001z11000xzxxzzxxxxxxzzxxzzxzxzzxzxxxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
