class c_1701255_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701255_6;
    c_1701255_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzzzx111z00xz000z0xzzx0110zxx01xzxzzxzxxzzxxxzxzxzzxxxxzzzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
