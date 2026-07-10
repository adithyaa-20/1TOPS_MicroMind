class c_1704588_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704588_6;
    c_1704588_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz01xzx0z1100x0xz0001101x1z1zz1zzzzxxzxxxzzxxzxzxxxxzxxxzxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
