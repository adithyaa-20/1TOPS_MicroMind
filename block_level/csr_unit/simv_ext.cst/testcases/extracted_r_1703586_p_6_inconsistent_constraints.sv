class c_1703586_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703586_6;
    c_1703586_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1xxz0z1xxx0x00zxzx0z11z011x000xzxxxxxzxxxzxxzxxzzxxxxxxzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
