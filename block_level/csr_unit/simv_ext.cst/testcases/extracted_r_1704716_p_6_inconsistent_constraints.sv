class c_1704716_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704716_6;
    c_1704716_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1xx0z0z001x11x0xz000x0101101z1zzxxxxxzxxzzzzzxzxzxzxxxzxxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
