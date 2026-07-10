class c_1702522_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702522_6;
    c_1702522_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1xz110001xzxxxzx0xz0zxz1x011x0xxxxxxzxzxxxxxzzxxxxxxzxzzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
