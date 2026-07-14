class c_339_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_339_5;
    c_339_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zzx0xx0xxz1z1zxx101z1zzxz0z0zzzxxxxzzxxzxxxzxzzxxzxzzxzzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
