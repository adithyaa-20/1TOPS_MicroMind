class c_1704328_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704328_6;
    c_1704328_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zxxz00110xxxzzx0xx10xxx1xx0x11zzzxxzzxxzxzxxzxxxzxxzxxxzxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
