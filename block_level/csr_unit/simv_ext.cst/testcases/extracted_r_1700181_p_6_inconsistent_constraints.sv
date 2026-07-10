class c_1700181_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700181_6;
    c_1700181_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1z111011x0zz0xzx1xzzx1zxz0xz1xxxzxzxxzxxxxxxxzxxxzxxxzzxxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
