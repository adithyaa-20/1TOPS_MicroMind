class c_1700261_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700261_6;
    c_1700261_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000101xxz1110x0z11z0x1x000xz0x0xxxzzzxxxzxxxzxxxxxzxzzzxzzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
