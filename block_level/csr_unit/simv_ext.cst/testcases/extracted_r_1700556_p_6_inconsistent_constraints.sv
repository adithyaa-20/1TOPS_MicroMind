class c_1700556_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700556_6;
    c_1700556_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x1z11001z1zx11x101xxx1x1x0101zxzxzzzxzzzzzxxzzxzxzxzxzxzxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
