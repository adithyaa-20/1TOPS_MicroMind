class c_1700325_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700325_6;
    c_1700325_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzzx1z01x1z1001zxzxxz1xx01zxz01xzzzxzxzxxzxzxxxxxxxzxzzxzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
