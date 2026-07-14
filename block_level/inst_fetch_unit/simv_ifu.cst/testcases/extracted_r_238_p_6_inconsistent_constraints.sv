class c_238_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_238_6;
    c_238_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zz110z1x10xx011z10xx01xxz1001zxzxxxzzzzzxxxxxzzxxzzxxzxxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
