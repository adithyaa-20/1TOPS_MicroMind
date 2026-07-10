class c_1701710_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701710_6;
    c_1701710_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx001x1x00xxxzzx1zx1x0x1zx100zzzxzxzxzxzxzxzxzxzxzzzzzxxxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
