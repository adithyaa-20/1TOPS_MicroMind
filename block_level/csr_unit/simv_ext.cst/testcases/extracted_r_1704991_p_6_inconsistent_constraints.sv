class c_1704991_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704991_6;
    c_1704991_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zx1x1xz1001zxxzzz110x0x111xxx0zxzzzxxzxzxzxzxxxxxxxxxzzxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
