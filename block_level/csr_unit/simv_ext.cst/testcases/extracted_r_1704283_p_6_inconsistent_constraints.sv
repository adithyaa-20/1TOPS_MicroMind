class c_1704283_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704283_6;
    c_1704283_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xz00zxzx1zx1x00x01xz000011zzz0xzzxxzzzzxzzzzxzzxxzxxxxzzxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
