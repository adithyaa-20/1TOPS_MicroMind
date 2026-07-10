class c_1704036_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704036_6;
    c_1704036_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11zxxz010xxxz0xz1zz1zx1z0zx1101xzzxzzzzxzzxzxxxxxxxxzzzxxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
