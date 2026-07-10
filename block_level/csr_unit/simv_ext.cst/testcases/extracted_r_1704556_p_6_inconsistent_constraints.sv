class c_1704556_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704556_6;
    c_1704556_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1010x010xxxxx1110zxx0z11110x0z0zxzzzzzzzxzxzxzxxxxxxzxzxzzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
