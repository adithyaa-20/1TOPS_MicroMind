class c_1701596_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701596_6;
    c_1701596_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx1110xz0z01x1xzxx0z0x0zxz10xz1zzzzxxxxzzxzzzxxxzzzxxzxzzxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
