class c_1701768_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701768_6;
    c_1701768_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zx011zx100x11zxzz0x0100z011x10zxxzxzzzzxxxzzzzzxzzxzzzzxxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
