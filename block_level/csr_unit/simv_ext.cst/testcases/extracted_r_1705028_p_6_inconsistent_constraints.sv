class c_1705028_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705028_6;
    c_1705028_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx01x11xz0xzx0zxz1xx110z1xz1xx1zzzzzzzzzzzxxxzzxxxzxxzxzxzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
