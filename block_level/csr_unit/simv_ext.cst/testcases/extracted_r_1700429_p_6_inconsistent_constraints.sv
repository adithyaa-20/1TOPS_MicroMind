class c_1700429_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700429_6;
    c_1700429_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1z1z11x10zx0z10z001110x0x1z000xzzxxzzzzxxxzzxzzxzxxxzxxxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
