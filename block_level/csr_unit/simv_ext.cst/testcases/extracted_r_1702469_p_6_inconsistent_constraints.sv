class c_1702469_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702469_6;
    c_1702469_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx0x00x100xx0zz0z0011zz010z01xzxxzxzxzzxzzxxzxxxzxzxzxxxzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
