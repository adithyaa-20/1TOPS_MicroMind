class c_1700995_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700995_6;
    c_1700995_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011100z1zxz0zx00xzzz0x110x1xxzzzxzxzxxxxxxxxxxxxxzzzxzxxzzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
