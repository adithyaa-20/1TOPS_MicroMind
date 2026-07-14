class c_236_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_236_6;
    c_236_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z1z00z1xxxxxz0xxx1zz000z1zxxz0zzxxzxxzzzxzzxxxzzxxxzxxxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
