class c_1700706_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700706_6;
    c_1700706_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zxx110x11xx0x0001z0z10zz1xx0xzxxzzzzxxxzxxzxzzxxzxzxxzxxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
