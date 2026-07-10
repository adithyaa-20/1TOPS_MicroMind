class c_1700154_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700154_6;
    c_1700154_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z100x0zzxzxz0z110x100xz1z1x11z1xzxzxzxzxzxxzxxxzxzzzxxzxxxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
