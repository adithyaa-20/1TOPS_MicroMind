class c_1704440_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704440_6;
    c_1704440_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z0x0z0011x0zx111x110xx1xz0xzz1xzxzxzzzxxzzzxzxzxxzzxzzxzzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
