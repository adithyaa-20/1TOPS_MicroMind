class c_1702041_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702041_6;
    c_1702041_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx10x11zzxzxxx01xx11xzxz111x10zzzzxxxzxzxxzzxxxzxxzzxzzxxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
