class c_1702790_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702790_6;
    c_1702790_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1011x100z0x0zx00z0x0xz0z1xzx0z0zxxzzzxzxzxzxzzzzzzzzxzzxzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
