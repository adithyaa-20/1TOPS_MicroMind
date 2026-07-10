class c_1704618_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704618_6;
    c_1704618_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0z011x100z11001x1zx00110z0zx0zxzxzxxxxzzzzzxzxzxxxxzxxxzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
