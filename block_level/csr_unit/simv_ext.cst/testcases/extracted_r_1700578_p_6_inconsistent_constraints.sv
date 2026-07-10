class c_1700578_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700578_6;
    c_1700578_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z00x10xzz1z1zxzzzzx011x1z0zxz0x1zxzxxxzxzzxxzzxzxzxxzzxzzxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
