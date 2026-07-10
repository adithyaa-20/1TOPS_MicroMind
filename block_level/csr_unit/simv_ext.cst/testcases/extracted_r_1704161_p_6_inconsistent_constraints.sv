class c_1704161_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704161_6;
    c_1704161_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z00xz01z11z1xx11xz0110z001xxx1xxzxzxxzzzxxzzxxxzzzzzzzxzxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
